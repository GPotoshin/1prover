package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"
import "core:strings"
import "z3"

/*
	Expression :: union { Variable, ^Negation, ^Sum }

For Z3 a union is a type like the pointers: it is nil, or it has a constructor for each of the variants. Its Record has the variants as
its fields, where only one of them is there. A pointer to a union goes to a struct with the union in its only field.
*/

is_inductive :: proc(type: ^Type) -> bool { return type.kind == .Pointer && !heap_pointer(type) || type.kind == .Union }
is_union :: proc(type: ^Type) -> bool { return type != nil && type.kind == .Union }

read_variants :: proc(record: ^Record, variants: []^ast.Expr, kind: ast.Union_Type_Kind) -> (fields: []Param, ok: bool) {
	if kind == .shared_nil do return
	fields = make([]Param, len(variants))
	for variant, i in variants {
		type := read_type(variant, variant.pos) or_return
		if type.kind == .Slice || type.kind == .Array && has_struct(type.element) do return
		fields[i] = {strings.clone(text_of_type(type)), type}
	}
	return fields, true
}

// A pointer to a number or a union goes to a struct with only that in it, which nobody sees.
holder_of :: proc(type: ^Type) -> ^Record {
	key := fmt.tprintf("^!%d", number_of(type))
	if known, is_known := verifier.records[key]; is_known do return known
	holder := new_clone(Record{name = strings.clone(text_of_type(type)), fields = make([]Param, 1), complete = true, is_holder = true})
	holder.fields[0] = {"value", type}
	verifier.records[strings.clone(key)] = holder
	append(&verifier.records_in_order, holder)
	return holder
}

is_holder :: proc(record: ^Record) -> bool { return record.is_holder }
type_behind :: proc(pointer: ^Type) -> ^Type { return pointer.record.fields[0].type if is_holder(pointer.record) else type_of_record(pointer.record) }

union_in_code :: proc(expression: ^ast.Expr) -> ^Type {
	expression := strip_parens(expression)
	record: ^Record
	if name := plain_name(expression); name != "" && find_declaration(name) != nil do record = read_record(name)
	else if call, is_call := expression.derived_expr.(^ast.Call_Expr); is_call && plain_name(call.expr) != "" do record = record_in_code(expression)
	return type_of_record(record) if record != nil && record.is_union else nil
}

variant_of :: proc(type, variant: ^Type) -> int { for field, i in type.record.fields do if field.type == variant do return i; return -1 }

// What Odin converts by itself: one of the variants, or nil
to_union :: proc(value: Value, type: ^Type) -> (result: Value, ok: bool) {
	if value.type == type do return value, true
	if value.kind == .Nil do return zero(type), !type.record.has_no_nil
	value := value
	position := variant_of(type, value.type)
	if without_type(value) || position < 0 do for field, i in type.record.fields {
		fitting, fits := coerce(value, field.type)
		if !fits do continue
		if position >= 0 do return value, false
		position, value = i, fitting
	}
	if position < 0 do return value, false
	if type.record.name == CSTRING {
		bytes, is_literal := known_bytes_of(value.ast)
		if !is_literal || slice.contains(bytes, 0) do return value, false
	}
	declare_record(type.record)
	return {type = type, ast = apply(type.record.makers[position], stored(type.record.fields[position].type, value))}, true
}

// In a switch a literal is compared like a variable, and that is another question for a cstring, see binary_with_types().
as_case :: proc(value: Value, type: ^Type) -> Value { return coerce(value, type) or_else value if type != nil && type.kind == .Union && type.record.name == CSTRING else value }

has_variant :: proc(value: Value, position: int) -> Term {
	declare_record(value.record)
	for maker, i in value.record.makers do if is_app_of(value.ast, maker) do return true_formula if i == position else false_formula
	return apply(value.record.testers[position], value.ast)
}

read_variant :: proc(e: ^ast.Type_Assertion, state: ^State) -> (value: Value, is_there: Term, ok: bool) {
	whole := evaluate(e.expr, state) or_return
	if whole.kind != .Union do return {}, nil, unsupported(e.pos, "'.(T)' on something that isn't a union")
	position := 0
	if _, is_maybe := e.type.derived_expr.(^ast.Unary_Expr); is_maybe {
		if len(whole.record.fields) != 1 do return {}, nil, unsupported(e.pos, "'.?' on a union with several variants")
	} else do position = variant_of(whole.type, read_type(e.type, e.pos) or_return)
	if position < 0 do return {}, nil, unsupported(e.pos, "a type that isn't in the union")
	return get_field(whole, position), has_variant(whole, position), true
}

pointer_to :: proc(value: Value) -> (pointer: Value, ok: bool) {
	if value.kind == .Record && len(value.record.heap_fields) == 0 do return make_struct(type_of_pointer(value.record), fields_of(value)), true
	if value.type == nil || value.kind == .Record || value.kind == .Slice || value.kind == .Procedure || value.kind == .Pointer || value.kind == .Map || without_type(value) do return
	return make_struct(pointer_type(value.type), {value}), true
}

behind :: proc(pointer: Value) -> Value {
	return get_field(pointer, 0) if is_holder(pointer.record) else make_struct(type_of_record(pointer.record), fields_of(pointer))
}

Type_Case :: struct {
	condition: Term,
	variable: Value,
}

type_case :: proc(value: Value, types: []^Type) -> (result: Type_Case, ok: bool) {
	result = {false_formula, value}
	for type in types {
		position := variant_of(value.type, type)
		if position < 0 && type.kind != .Nil do return
		result.condition = or(result.condition, is_nil(value) if position < 0 else has_variant(value, position))
		if len(types) == 1 && position >= 0 do result.variable = get_field(value, position)
	}
	return result, true
}

execute_type_switch :: proc(statement: ^ast.Type_Switch_Stmt, states: [dynamic]State) -> (out: [dynamic]State, ok: bool) {
	tag, is_in := statement.tag.derived_stmt.(^ast.Assign_Stmt)
	if !is_in || len(tag.lhs) != 1 || len(tag.rhs) != 1 do return {}, unsupported(statement.pos, "this switch")
	Switch :: struct {
		name: string,
		values: []Value,
	}
	data := Switch{name_of_identifier(tag.lhs[0]) or_return, make([]Value, len(states))}
	for &state, i in states {
		data.values[i] = evaluate_outer(tag.rhs[0], &state, false) or_return
		if data.values[i].kind != .Union do return {}, unsupported(statement.pos, "a switch over the type of something that isn't a union")
	}
	rest: [dynamic]State
	out, rest = execute_cases(statement, statement.body, states, &data, proc(data: ^Switch, clause: ^ast.Case_Clause, state: ^State, i: int) -> (inside: State, ok: bool) {
		types := make([]^Type, len(clause.list))
		for &type, j in types do type = type_nil if plain_name(clause.list[j]) == "nil" else read_type(clause.list[j], clause.pos) or_return
		this, fits := type_case(data.values[i], types)
		if !fits do return {}, unsupported(clause.pos, "a case that isn't in the union")
		inside = fork(state, this.condition if len(types) > 0 else true_formula)
		append(&inside.env, Binding{name = data.name, value = this.variable})
		assume(state, not(this.condition))
		return inside, true
	}) or_return
	append(&out, ..rest[:])
	return out, true
}

case_of :: proc(part: ^Ast_Node, whole: Value, scope: ^Scope, covered: []bool = nil, has_nil: ^bool = nil) -> (this: Type_Case, ok: bool) {
	types := make([]^Type, len(variables_of(part)))
	for label, i in variables_of(part) {
		types[i] = type_nil if label.type_name.name == "nil" else named_type(label, label.type_name) or_return
		if position := variant_of(whole.type, types[i]); position >= 0 && covered != nil do covered[position] = true
		if has_nil != nil do has_nil^ ||= types[i] == type_nil
	}
	this, ok = type_case(whole, types)
	if !ok do clause_error(part, "this isn't one of the types in the union")
	return
}

evaluate_type_switch :: proc(node: ^Ast_Node, scope: ^Scope) -> (value: Value, ok: bool) {
	name := first(node).children[0].text
	whole := evaluate_node(last(first(node)), scope) or_return
	if whole.kind != .Union do return {}, clause_error(node, "this isn't a union, so its type is always the same")
	covered := make([]bool, len(whole.record.fields))
	has_nil, is_complete := false, false
	conditions: [dynamic]Term
	results: [dynamic]Value
	for part in node.children[1:] {
		if is_complete do return {}, clause_error(part, "after the case for all others there can't be another one")
		this := case_of(part, whole, scope, covered, &has_nil) or_return
		is_complete = len(variables_of(part)) == 0
		append(&conditions, true_formula if is_complete else this.condition)
		append(&scope.bound, Binding{name = name, value = this.variable})
		defer pop(&scope.bound)
		inside, _ := branches_of(scope, bool_value(this.condition))
		append(&results, evaluate_part(last(part), node, &inside) or_return)
	}
	if !is_complete {
		for is_there, i in covered do if !is_there do return {}, clause_error(node, "in this switch the case '%s' is missing", whole.record.fields[i].name)
		if !has_nil && !whole.record.has_no_nil do return {}, clause_error(node, "in this switch the case 'nil' is missing, unless it's a union #no_nil {{...}}")
	}
	if len(results) == 0 do return {}, clause_error(node, "a switch needs a case")
	value = results[len(results)-1]
	#reverse for result, i in results[:len(results)-1] {
		value, ok = choose(bool_value(conditions[i]), result, value)
		if !ok do return {}, clause_error(node.children[i+1], "the case has another type than the ones after it")
	}
	return value, true
}

// Is 'part' somewhere inside of 'whole', like whole.left? That is so if on the way there everything is what it is read as, which is what
// 'when' says.
part_of :: proc(part, whole: Term) -> (when_: Term, ok: bool) {
	when_ = true_formula
	is_smaller := false
	part := part
	for part != whole {
		if ast_kind(part) != .APP_AST || function_kind(function_of(part)) != z3.OP_DT_ACCESSOR do return
		getter := function_of(part)
		part = argument(part, 0)
		for record in verifier.records_in_order {
			for other in record.pointer_getters do if other == getter {
				when_, is_smaller = and(not(apply(record.is_nil, part)), when_), true
			}
			if len(record.testers) > 0 do for other, i in record.getters do if other == getter {
				when_, is_smaller = and(apply(record.testers[i], part), when_), true
			}
		}
	}
	return when_, is_smaller
}

// In 'case ^Sum' the union is a ^Sum. If it is written as one everywhere, then only that case is left of every pred.
with_known_variants :: proc(formula: Term) -> Term {
	MOST :: 16
	formula, known := formula, true_formula
	for _ in 0..<MOST {
		parts := conjuncts(formula)
		found := false
		for part in parts {
			record, position := known_variant(part) or_continue
			whole := argument(part, 0)
			inside := fresh_constant("inside", z3.get_range(z3_context, record.getters[position]))
			written := apply(record.makers[position], inside)
			swaps: Swaps
			if record.is_nil != nil do swap(&swaps, apply(record.is_nil, whole), false_formula)
			swap(&swaps, apply(record.getters[position], whole), inside)
			swap(&swaps, whole, written)
			for tester, i in record.testers do swap(&swaps, apply(tester, whole), true_formula if i == position else false_formula)
			formula = swapped(formula, swaps)
			known = and(known, equal(whole, written))
			found = true
			break
		}
		if !found do break
	}
	return and(formula, known)
}

known_variant :: proc(fact: Term) -> (record: ^Record, position: int, ok: bool) {
	if !is_application(fact) || argument_count(fact) != 1 do return
	for record in verifier.records_in_order do for tester, i in record.testers do if tester == function_of(fact) {
		return record, i, !is_app_of(argument(fact, 0), record.makers[i])
	}
	return
}
