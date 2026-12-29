package main

import "core:fmt"
import "core:odin/ast"
import "core:strings"

// A tagged node is a location, not the tree obtained by following all
// of its pointers. The pointer datatype is nil | address(Zahl). Each
// mutable field has one versioned column indexed by the address.
// Environment snapshots therefore capture the whole heap for old/at.
Heap_Column :: struct {
	name, field: string,
	type: ^Type,
}

heap_pointer :: proc(t: ^Type) -> bool {
	return t != nil && t.kind == .Pointer && len(t.record.heap_fields) != 0
}

heap_column :: proc(r: ^Record, name: string) -> string {
	return fmt.tprintf("#heap.%s.%s", r.name, name)
}

register_heap :: proc(r: ^Record) -> bool {
	add_column :: proc(name, field: string, elem: ^Type) {
		for c in verifier.heap_columns do if c.name == name do return
		append(&verifier.heap_columns, Heap_Column{strings.clone(name), field, unique_type({kind = .Map, element = elem})})
	}
	for field in r.fields {
		t := field.type
		if t.kind == .Slice do t = t.element
		if t.kind == .Pointer && t.record == r do continue
		if field.type != type_int && field.type != type_bool do return false
	}
	r.heap_fields = r.fields
	r.fields = make([]Param, 1)
	r.fields[0] = {"#address", type_zahl}
	for field in r.heap_fields {
		if field.type.kind != .Slice {
			key := heap_column(r, field.name)
			add_column(key, field.name, field.type)
			if field.type == type_bool do append(&verifier.heap_columns, Heap_Column{false_count_name(key), field.name, type_nat})
			continue
		}
		// Header rebinding is unsupported. Different headers can start
		// at different offsets in the same store, including partial overlap.
		add_column(heap_column(r, field.name), "", type_zahl)
		add_column(heap_column(r, length_name(field.name)), "", type_int)
		add_column(heap_column(r, "#cells"), "#cells", field.type.element)
	}
	return true
}

heap_address :: proc(pointer: Value) -> Term {
	return get_field(pointer, 0).ast
}

heap_member :: proc(pointer: Value, name: string) -> ^Type {
	if heap_pointer(pointer.type) do for field in pointer.record.heap_fields do if field.name == name do return field.type
	return nil
}

heap_read :: proc(env: []Binding, pointer: Value, name: string) -> (value: Value, ok: bool) {
	column := lookup(env, heap_column(pointer.record, name))
	if column == nil do return
	t := column.value.type.element
	return as_int({type = t, ast = element_at(column.value.ast, heap_address(pointer))}), true
}

// Slice fields can be indexed and measured. A detached snapshot must
// never escape to code that might keep using it after another write.
heap_span :: proc(env: []Binding, owner: Value, name: string) -> (span: Value, ok: bool) {
	t := heap_member(owner, name)
	if t == nil || t.kind != .Slice do return
	base := heap_read(env, owner, name) or_return
	n := heap_read(env, owner, length_name(name)) or_return
	cells := lookup(env, heap_column(owner.record, "#cells"))
	if cells == nil do return
	return {type = t, ast = cells.value.ast, len = length_if(is_length(n.ast), n.ast), special = base.ast}, true
}

heap_slot :: proc(span: Value, index: Term) -> Term { return add(span.special.(Term), index) }

heap_span_in_code :: proc(expr: ^ast.Expr, state: ^State) -> (span: Value, ok: bool) {
	if len(verifier.heap_columns) == 0 do return
	field := strip_parens(expr).derived_expr.(^ast.Selector_Expr) or_return
	if !heap_slice_name(field.field.name) do return
	owner := evaluate(field.expr, state) or_return
	span = heap_span(state.env[:], owner, field.field.name) or_return
	has_to_hold(state, not(is_nil(owner)), field.pos.line, "a pointer is nil at its slice field")
	return span, true
}

heap_slice_name :: proc(name: string) -> bool {
	for r in verifier.records_in_order do for field in r.heap_fields do if field.name == name && field.type.kind == .Slice do return true
	return false
}

heap_span_in_clause :: proc(node: ^Ast_Node, scope: ^Scope) -> (span: Value, ok: bool) {
	if len(verifier.heap_columns) == 0 || node.type != .Field || !heap_slice_name(node.text) do return
	owner := evaluate_node(first(node), scope) or_return
	return heap_span(scope.env, owner, node.text)
}

// Evaluate the address once, before the RHS, just as for a[i].
// Return the column binding and the absolute slot for the existing
// assignment machinery. Never mutate the pointer binding itself.
heap_target :: proc(lhs: ^ast.Expr, state: ^State) -> (column: ^Binding, index: Term, ok: bool) {
	if len(verifier.heap_columns) == 0 do return nil, nil, true
	#partial switch e in strip_parens(lhs).derived_expr {
	case ^ast.Selector_Expr:
		candidate := false
		for c in verifier.heap_columns do candidate ||= c.field == e.field.name
		if !candidate do break
		owner := evaluate(e.expr, state) or_return
		if !heap_pointer(owner.type) do break
		if t := heap_member(owner, e.field.name); t == nil || t.kind == .Slice do return nil, nil, unsupported(e.pos, "replacing a heap slice")
		has_to_hold(state, not(is_nil(owner)), e.pos.line, fmt.tprintf("a pointer is nil at its field '%s'", e.field.name))
		column, index = lookup(state.env[:], heap_column(owner.record, e.field.name)), heap_address(owner)
	case ^ast.Index_Expr:
		span, found := heap_span_in_code(e.expr, state)
		if !found do break
		slot := checked_index(e, span.len, state) or_return
		column, index = lookup(state.env[:], heap_column(span.element.record, "#cells")), heap_slot(span, slot)
	}
	if index != nil && column == nil do return nil, nil, unsupported(lhs.pos, "a heap store without an active heap")
	return column, index, true
}

// A finite heap admits a rank for graph traversals even when the edges
// form cycles. Count live locations where one boolean field is false.
// No allocation, deallocation or whole-node replacement is modeled.
// Each store changes the count by the difference of two indicators.
false_count_name :: proc(column: string) -> string { return fmt.aprintf("%s#false", column) }

count_heap_write :: proc(state: ^State, name: string, before, after: Term) {
	count := find_ghost(state.env[:], false_count_name(name))
	if count == nil do return
	one, zero := int_const(1), int_const(0)
	delta := sub(if_then_else(before, one, zero), if_then_else(after, one, zero))
	count.value.ast = add(count.value.ast, delta)
	assume(state, at_most(zero, count.value.ast))
}

// Loop havoc and procedure frames use the direct call graph in
// find_changes. An indirect callee cannot silently enlarge that frame.
check_heap_call :: proc(callee, direct: ^Theorem, call: ^ast.Call_Expr) -> bool {
	for c in verifier.heap_columns do if callee.changed_ghosts[c.name] && (direct == nil || !direct.changed_ghosts[c.name]) {
		return unsupported(call.pos, "an indirect call that writes the heap")
	}
	return true
}
