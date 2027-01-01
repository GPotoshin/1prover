package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"
import "core:strconv"

/*
A slice that only exists in clauses is a value and not memory: []Nat, []Tree for a Tree of the clauses, what a pred returns, and every slice in a type
that is declared in a clause. For Z3 it is a list, so what goes from x to x[1:] works as it does for any pointer:

	{a, b}      a node with a, then one with b, then nil
	{a, ..x}    a node with a before x
	x[0]        what is in the first node
	x[1:]       the next node

What len(x), x[i], x[i:], x[:i] and {..x, a} are is in built_in.1prover.
*/

LIST :: "List_Of"
@(rodata)
LISTS := []string{"list_length", "list_element", "list_rest", "list_front", "list_joined"}
FIRST, REST :: 0, 1

is_list :: proc(type: ^Type) -> bool { return type != nil && type.kind == .Pointer && type.record != nil && type.record.declared_name == LIST }

// What isn't in the code is a list everywhere. The parameters of a pred and a lemma are only one if nothing in the code can be in it.
make_list :: proc(type: ^Type_Name, always := false) {
	is_only_in_clauses :: proc(type: Type_Name) -> bool {
		if type.inside != nil do return is_only_in_clauses(type.inside^)
		if type.is_polymorphic || type.is_procedure do return false
		declaration := find_declaration(type.name)
		return number_in_clause(type.name) != nil || declaration != nil && declaration.pos.file == IN_CLAUSE
	}
	always := always || type.is_slice && is_only_in_clauses(type^)
	if type.inside != nil do make_list(type.inside, always)
	for &argument in type.arguments do make_list(&argument, always)
	if !type.is_slice || !always do return
	element := new_clone(type^)
	element.is_slice = false
	if element.inside != nil && !element.is_pointer do element = element.inside
	arguments := make([]Type_Name, 1)
	arguments[0] = element^
	type^ = {name = LIST, is_pointer = true, arguments = arguments}
}

// The same for a type that is declared in a clause
make_lists_in_code :: proc(declaration: ^ast.Stmt) {
	for node in nodes_in(declaration) do if array, is_array := node.derived.(^ast.Array_Type); is_array && array.len == nil && array.tag == nil {
		call := ast.new(ast.Call_Expr, array.pos, array.end)
		call.expr, call.args = identifier(array, LIST), make([]^ast.Expr, 1)
		call.args[0] = array.elem
		pointer := ast.new(ast.Pointer_Type, array.pos, array.end)
		pointer.elem = call
		array.derived, array.derived_expr = pointer, pointer
	}
}

// {a, b} and {a, ..x}. The last ones can be a list already.
list_of_values :: proc(type: ^Type, elements: []Value, end: Value = {}) -> (list: Value, ok: bool) {
	list = end if end.type != nil else zero(type)
	#reverse for element in elements do list = make_struct(type, {coerce(element, type.record.fields[FIRST].type) or_return, list})
	return list, true
}

evaluate_literal :: proc(node: ^Ast_Node, scope: ^Scope) -> (value: Value, ok: bool) {
	if node.type_name.name != "" do return evaluate_array(node, scope)
	elements: [dynamic]Value
	type: ^Type
	for child in node.children {
		element := evaluate_node(first(child) if child.type == .Rest else child, scope) or_return
		if child.type == .Rest {
			if !is_list(element.type) do return {}, clause_error(child, "'..' only works for a slice of the clauses, like a '[]Nat', and '%s' is %s", text_of_node(first(child)), kind_of(element))
			type = element.type
		}
		append(&elements, element)
	}
	if type == nil do return {type = type_literal, special = elements[:]}, true
	list := zero(type)
	#reverse for element, i in elements {
		if node.children[i].type == .Rest do list = element if is_empty_list(list) else use_built_in("list_joined", node, {element, list}, scope) or_return
		else if list, ok = list_of_values(type, {element}, list); !ok do return {}, clause_error(node.children[i], "this can't be in a '%s'", text_of_type(type))
	}
	return list, true
}

// [3]int{1, 2, 3} | [?]int{1, 2} | []int{1, 2} | [Direction]int{.North = 1, .South = 2}
evaluate_array :: proc(node: ^Ast_Node, scope: ^Scope) -> (value: Value, ok: bool) {
	name := node.type_name
	if name.is_counted do name.is_counted, name.length = false, make_node(.Int, node.line, fmt.aprint(len(node.children)))
	type := named_type(node, name, allow_slice = true) or_return
	if type.kind != .Array && type.kind != .Slice do return {}, clause_error(node, "'%s' has no elements", text_of_type(type))
	value = zero(type)
	has_keys := false
	for child, i in node.children {
		at := i
		if child.type == .Set {
			position, is_key := position_in(type, evaluate_node(first(child), scope) or_return)
			n, is_known := known_number(position)
			if !is_key || !is_known || n < 0 || type.kind == .Array && int(n) >= type.length do return {}, clause_error(first(child), "'%s' isn't the place of an element", text_of_node(first(child)))
			at, has_keys = int(n), true
		} else if child.type == .Rest do return {}, clause_error(child, "'..' only works in {{a, ..x}} without a type")
		element, fits := coerce(evaluate_node(last(child) if child.type == .Set else child, scope) or_return, type.element)
		if !fits do return {}, clause_error(child, "this can't be in a '%s'", text_of_type(type))
		value.ast = with_element(value.ast, int_const(i64(at)), stored(type.element, element))
	}
	if type.kind == .Slice do value.len = int_const(i64(len(node.children)))
	else if !has_keys && len(node.children) != type.length && len(node.children) > 0 do return {}, clause_error(node, "%d elements for '%s'", len(node.children), text_of_type(type))
	return value, true
}

is_empty_list :: proc(list: Value) -> bool { sort_of(list.type); return is_app_of(list.ast, list.record.make_nil) }
is_empty :: proc(type: ^Type) -> Term { return zero(type).ast } // the list without anything in it

use_built_in :: proc(name: string, node: ^Ast_Node, args: []Value, scope: ^Scope) -> (value: Value, ok: bool) {
	for pred in verifier.preds do if pred.is_built_in && pred.name == name && pred.original == nil do return evaluate_pred(node, pred, args, scope)
	return {}, clause_error(node, "'%s' isn't there", name)
}

// The node after this many
rest_of_list :: proc(list: Value, count: i64) -> Value {
	list := list
	for _ in 0..<count do list = get_field(list, REST)
	return list
}

// With a number that is written there Z3 sees the nodes, and not a pred that it has to open first.
MOST_WRITTEN_NODES :: 16

element_of_list :: proc(node: ^Ast_Node, list, index: Value, scope: ^Scope) -> (value: Value, ok: bool) {
	if index.kind != .Int do return {}, clause_error(node, "the index doesn't work on these types")
	at, is_known := known_number(index.ast)
	if list.kind == .Literal {
		elements := list.special.([]Value)
		if is_known && 0 <= at && at < i64(len(elements)) do return elements[at], true
		return {}, clause_error(node, "the index doesn't work on these types")
	}
	if is_known && 0 <= at && at < MOST_WRITTEN_NODES do return get_field(rest_of_list(list, at), FIRST), true
	return use_built_in("list_element", node, {list, index}, scope)
}

part_of_list :: proc(node: ^Ast_Node, list: Value, ends: [2]Term, scope: ^Scope) -> (value: Value, ok: bool) {
	value = list
	low := int_value(ends[0] if ends[0] != nil else int_const(0))
	if ends[1] != nil do value = use_built_in("list_front", node, {value, int_value(ends[1])}, scope) or_return
	if at, is_known := known_number(low.ast); is_known && 0 <= at && at < MOST_WRITTEN_NODES do return rest_of_list(value, at), true
	return use_built_in("list_rest", node, {value, low}, scope)
}

// len(x) == 2 is x != nil && x.rest != nil && x.rest.rest == nil.
compare_length :: proc(node: ^Ast_Node, scope: ^Scope) -> (value: Value, is_one: bool) {
	op := node.id
	if op not_in (bit_set[Node_Id]{.Eq, .Neq, .Geq, .Gtr, .Leq, .Less}) do return
	length, number := first(node), last(node)
	if number.type == .Func {
		length, number = number, length
		op = .Leq if op == .Geq else .Less if op == .Gtr else .Geq if op == .Leq else .Gtr if op == .Less else op
	}
	if length.type != .Func || length.text != "len" || len(length.children) != 1 || number.type != .Int do return
	count := i64(strconv.parse_int(number.text) or_return)
	if count >= MOST_WRITTEN_NODES do return
	before := len(verifier.calculations)
	// A projected header has no list or element getter to evaluate.
	if len(verifier.heap_columns) > 0 && first(length).type == .Field && heap_slice_name(first(length).text) do return
	if _, known := clause_view_length(first(length), scope); known do return
	list, ok := evaluate_node(first(length), scope)
	if !ok || !is_list(list.type) {
		resize(&verifier.calculations, before)
		return
	}
	has_at_least :: proc(list: Value, count: i64) -> Term {
		all := true_formula
		for i in 0..<count do all = and(all, not(is_nil(rest_of_list(list, i))))
		return all
	}
	#partial switch op {
	case .Geq: return bool_value(has_at_least(list, count)), true
	case .Gtr: return bool_value(has_at_least(list, count + 1)), true
	case .Less: return bool_value(not(has_at_least(list, count))), true
	case .Leq: return bool_value(not(has_at_least(list, count + 1))), true
	}
	is_it := and(has_at_least(list, count), is_nil(rest_of_list(list, count)))
	return bool_value(is_it if op == .Eq else not(is_it)), true
}

/*
What follows from the definitions of these preds, but only by an induction, so Z3 wouldn't find it. test/lists proves every line of it with
-disable:lemmas, which switches this off. It is said about the closed ones, and an open one is always equal to one of these.
*/
add_laws_of_lists :: proc(node: ^Ast_Node, pred: ^Pred) {
	if without_lemmas || pred.original == nil || !slice.contains(LISTS, pred.name) do return
	type := type_of_pointer(pred.param_types[0].record)
	of :: proc(name: string, type: ^Type) -> ^Pred {
		for other in verifier.preds do if other.is_built_in && other.name == name && other.original != nil && !other.failed && len(other.param_types) > 0 && other.param_types[0] == type do return other
		return nil
	}
	if of("list_length", type) == nil do for original in verifier.preds do if original.is_built_in && original.name == "list_length" && original.original == nil {
		if declare_recursive(node, instance_of_pred(original, pred.type_names, nil)) != true do return
		break
	}
	Lists :: struct { pred, length, element, rest, front, joined: ^Pred }
	l := Lists{pred, of("list_length", type), of("list_element", type), of("list_rest", type), of("list_front", type), of("list_joined", type)}
	// Only if all of them are there, and not again when another one comes
	are_new :: proc(l: Lists, preds: ..^Pred) -> bool { return !slice.contains(preds, nil) && slice.contains(preds, l.pred) }
	law :: proc(says, trigger: Term, variables: ..Term) { append(&verifier.definitions_of_preds, for_all(variables, {pattern(trigger)}, says)) }
	call :: proc(pred: ^Pred, args: ..Term) -> Term { return apply(pred.closed_declaration, ..args) }
	sort := sort_of(type)
	x, y, z := fresh_constant("x", sort), fresh_constant("y", sort), fresh_constant("z", sort)
	i, j, zero := fresh_constant("i", int_sort), fresh_constant("j", int_sort), int_const(0)
	size, sum := call(l.length, x), add(i, j)
	are_natural := and(at_most(zero, i), at_most(zero, j))
	if are_new(l, l.rest) {
		part := call(l.rest, x, i)
		law(equal(call(l.length, part), if_then_else(at_most(i, zero), size, if_then_else(at_most(i, size), sub(size, i), zero))), call(l.length, part), x, i)
		law(implies(at_most(size, i), equal(part, is_empty(type))), part, x, i)
		law(implies(are_natural, equal(call(l.rest, part, j), call(l.rest, x, sum))), call(l.rest, part, j), x, i, j)
	}
	if are_new(l, l.front) {
		part := call(l.front, x, i)
		law(equal(call(l.length, part), if_then_else(at_most(i, zero), zero, if_then_else(at_most(i, size), i, size))), call(l.length, part), x, i)
		law(implies(at_most(size, i), equal(part, x)), part, x, i)
	}
	if are_new(l, l.joined) {
		whole := call(l.joined, x, y)
		law(equal(call(l.length, whole), add(size, call(l.length, y))), call(l.length, whole), x, y)
		law(equal(call(l.joined, whole, z), call(l.joined, x, call(l.joined, y, z))), call(l.joined, whole, z), x, y, z)
		law(equal(call(l.joined, x, is_empty(type)), x), call(l.joined, x, is_empty(type)), x)
	}
	if are_new(l, l.rest, l.element) {
		part := call(l.rest, x, i)
		law(implies(are_natural, equal(call(l.element, part, j), call(l.element, x, sum))), call(l.element, part, j), x, i, j)
		// The other end of the definition of x[i:]: what is there, and then x[i + 1:]
		begin := Value{type = l.element.result_type, ast = call(l.element, x, i), unbounded = l.element.result_range != .Int}
		if next, ok := list_of_values(type, {begin}, {type = type, ast = call(l.rest, x, add(i, int_const(1)))}); ok {
			law(implies(and(at_most(zero, i), less(i, size)), equal(part, next.ast)), apply(l.rest.open_declaration, x, i), x, i)
		}
	}
	if are_new(l, l.front, l.element) {
		part := call(l.element, call(l.front, x, i), j)
		law(implies(and(at_most(zero, j), less(j, i)), equal(part, call(l.element, x, j))), part, x, i, j)
	}
	if are_new(l, l.joined, l.element) {
		part := call(l.element, call(l.joined, x, y), i)
		law(implies(at_most(zero, i), equal(part, if_then_else(less(i, size), call(l.element, x, i), call(l.element, y, sub(i, size))))), part, x, y, i)
	}
	if are_new(l, l.joined, l.rest) {
		part := call(l.rest, call(l.joined, x, y), i)
		law(equal(part, if_then_else(at_most(i, size), call(l.joined, call(l.rest, x, i), y), call(l.rest, y, sub(i, size)))), part, x, y, i)
	}
	if are_new(l, l.joined, l.front, l.rest) {
		both := call(l.joined, call(l.front, x, i), call(l.rest, x, i))
		law(equal(both, x), both, x, i)
	}
}
