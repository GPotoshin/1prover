package main

import "core:fmt"
import "core:odin/ast"
import "core:strings"
import "z3"

/*
PROCEDURES AS PARAMETERS

	sort_by :: proc(data: $T/[]$E, less: proc(i, j: E) -> bool)

Inside of it 'less' is an unknown function, that always comes to an end and returns the same for the same arguments. So sort_by can only
get a procedure that clauses could use too, and that has no requires.

POLYMORPHIC PROCEDURES

One like that is proved once, for an E that nothing is known about. A call has its own instance of it. If a proof is only about some
types then the clause 'where' says which ones, as in Odin:

	where P == proc(i, j: E) -> bool, KIND == .Less
*/

MAX_PARAMS :: 4

read_procedure_type :: proc(type: ^ast.Proc_Type) -> ^Type {
	made := Type{kind = .Procedure}
	// The arena takes a copy, so what is built here can be on the stack.
	given: [MAX_PARAMS]^Type
	if type.params != nil do for field in type.params.list do for _ in 0..<max(len(field.names), 1) {
		if made.length == MAX_PARAMS do return nil
		parameter := read_type(field.type, field.pos) or_else nil
		if parameter == nil do return nil
		given[made.length] = parameter
		made.length += 1
	}
	made.params = given[:made.length]
	if type.results == nil do return unique_type(made)
	if len(type.results.list) != 1 || len(type.results.list[0].names) > 1 do return nil
	made.element = read_type(type.results.list[0].type, type.pos) or_else nil
	if made.element == nil || made.element.kind == .Slice || made.element.kind == .Procedure do return nil
	return unique_type(made)
}

procedure_value :: proc(theorem: ^Theorem) -> (value: Value, ok: bool) {
	if theorem.declaration == nil || !may_rely_on(theorem) || has_requires(theorem) || len(theorem.params) > MAX_PARAMS do return
	type := Type{kind = .Procedure, length = len(theorem.params), element = theorem.result.type}
	given: [MAX_PARAMS]^Type
	for param, i in theorem.params do given[i] = param.type
	type.params = given[:len(theorem.params)]
	return {type = unique_type(type), ast = true_formula, special = theorem}, true
}

unknown_procedure :: proc(name: string, type: ^Type) -> Value {
	sorts: [dynamic]^z3.Sort
	for param in type.params[:type.length] {
		append(&sorts, sort_of(param))
		if param.kind == .Slice do append(&sorts, int_sort)
	}
	unique := z3.ast_to_string(z3_context, fresh_constant(name, bool_sort))
	return {type = type, ast = true_formula, special = function(fmt.tprintf("%s!proc", unique), sorts[:], sort_of(type.element) if type.element != nil else bool_sort)}
}

// Is it a procedure, and not nil? For a parameter nobody knows that.
is_a_procedure :: proc(value: Value) -> Term {
	#partial switch known in value.special {
	case ^Theorem:      return true_formula
	case ^z3.Func_Decl: return apply(function(fmt.tprintf("%v!there", known), {}, bool_sort))
	}
	return false_formula
}

is_same_procedure :: proc(a, b: Value) -> bool {
	return (a.special.(^Theorem) or_else nil) == (b.special.(^Theorem) or_else nil) && (a.special.(^z3.Func_Decl) or_else nil) == (b.special.(^z3.Func_Decl) or_else nil)
}

apply_value :: proc(value: Value, args: []Value, closed := false) -> Value {
	if theorem, is_known := value.special.(^Theorem); is_known do return apply_procedure(theorem, args, closed, they_fit = true)
	if value.type.element == nil do return {} // it can only change what isn't in this procedure
	result := Value{type = value.type.element, ast = apply(value.special.(^z3.Func_Decl), ..procedure_arguments(args))}
	append(&verifier.applied, result.ast)
	verifier.comes_from_nowhere ||= has_floats(result.type)
	return to_int(result) if result.kind == .Int else result
}

evaluate_value_use :: proc(node: ^Ast_Node, procedure: Value, scope: ^Scope) -> (value: Value, ok: bool) {
	args: [dynamic]Value
	for arg in node.children {
		value := evaluate_node(arg, scope) or_return
		matches := len(args) < procedure.length
		if matches do value, matches = coerce(value, procedure.params[len(args)])
		if !matches do return {}, clause_error(arg, "'%s' has other parameters", node.text)
		append(&args, stored_int(value))
	}
	if len(args) != procedure.length do return {}, clause_error(node, "'%s' needs %d parameters", node.text, procedure.length)
	return apply_value(procedure, args[:], scope.closed), true
}

match_type :: proc(wanted: ^ast.Expr, type: ^Type, names: ^map[string]^Type) {
	if type == nil do return
	#partial switch t in strip_parens(wanted).derived_expr {
	case ^ast.Poly_Type:
		names[t.type.name] = type
		if t.specialization != nil do match_type(t.specialization, type, names)
	case ^ast.Array_Type: if type.kind == .Slice && !type.is_dynamic || type.kind == .Array do match_type(t.elem, type.element, names)
	case ^ast.Dynamic_Array_Type: if type.is_dynamic do match_type(t.elem, type.element, names)
	case ^ast.Pointer_Type: match_type(t.elem, type_behind(type) if type.kind == .Pointer else type, names)
	case ^ast.Call_Expr:
		if type.record != nil && type.kind != .Pointer && len(type.record.arguments) == len(t.args) do for argument, i in t.args do match_type(argument, type.record.arguments[i], names)
	}
}

instance_of :: proc(callee: ^Theorem, args: []Value) -> (instance: ^Theorem, ok: bool) {
	if !callee.lit.type.generic do return callee, true
	instance = new_clone(callee^)
	instance.type_names = {}
	i := 0
	for field in callee.lit.type.params.list do for _ in 0..<max(len(field.names), 1) {
		if i < len(args) do match_type(field.type, args[i].type, &instance.type_names)
		i += 1
	}
	for _, type in instance.type_names do known_for_numbers(type)
	if !read_signature(instance) do return instance, false
	// A Z3 declaration is monomorphic. A different instantiation can
	// still use the verified contract, but cannot reuse this function.
	if instance.declaration != nil {
		if instance.result.type != callee.result.type do instance.declaration = nil
		for param, i in instance.params do if param.type != callee.params[i].type do instance.declaration = nil
	}
	return instance, true
}

read_where :: proc(theorem: ^Theorem) -> (ok: bool) {
	if len(theorem.lit.where_clauses) == 0 do return true
	for field in theorem.lit.type.params.list do name_types(field.type, theorem.lit.where_clauses)
	for clause in theorem.lit.where_clauses {
		// Without the other ones, like intrinsics.type_is_ordered(T), it is proved for more than what the compiler lets through.
		equation, is_equation := clause.derived_expr.(^ast.Binary_Expr)
		if !is_equation || equation.op.kind != .Cmp_Eq || plain_name(equation.left) == "" do continue
		name := plain_name(equation.left)
		if is_type_name(theorem, name) {
			type := read_type(equation.right, theorem.lit.pos) or_return
			if known := verifier.type_names[name]; known != nil && known != type do return unsupported(theorem.lit.pos, "a call that isn't what the 'where' says")
			verifier.type_names[name] = type
		} else do theorem.constants[name] = equation.right
	}
	return true
}

// $E in []$E is a type that nothing is known about, if it isn't in the 'where'
name_types :: proc(type: ^ast.Expr, where_clauses: []^ast.Expr) {
	if type == nil do return // x := 5
	#partial switch t in type.derived_expr {
	case ^ast.Array_Type: name_types(t.elem, where_clauses)
	case ^ast.Dynamic_Array_Type: name_types(t.elem, where_clauses)
	case ^ast.Poly_Type:
		if t.specialization != nil do name_types(t.specialization, where_clauses)
		else if t.type.name not_in verifier.type_names {
			for clause in where_clauses do if equation, is_equation := clause.derived_expr.(^ast.Binary_Expr); is_equation && plain_name(equation.left) == t.type.name do return
			verifier.type_names[t.type.name] = unknown_type(t.type.name)
		}
	}
}

is_type_name :: proc(theorem: ^Theorem, name: string) -> bool {
	if theorem.lit.type.params != nil do for field in theorem.lit.type.params.list {
		if field.type != nil do if poly, is_poly := field.type.derived_expr.(^ast.Poly_Type); is_poly && poly.type.name == name do return true
	}
	return false
}

known_constant :: proc(theorem: ^Theorem, param: Param) -> Term {
	expression, is_known := theorem.constants[param.name]
	if !is_known do return nil
	be_quiet()
	state := State{path = true_formula}
	value, ok := evaluate_as(expression, &state, param.type, false)
	return value.ast if ok else nil
}

// name :: proc{f, g}: the one whose parameters fit. If there is more than one then it can only be used if they have the same clauses.
find_in_group :: proc(name: string, args: []Value) -> (found: ^Theorem) {
	value := find_declaration(name)
	if value == nil do return nil
	group, is_group := value.derived_expr.(^ast.Proc_Group)
	if !is_group do return nil
	be_quiet()
	has_unknown := false
	for member in group.args {
		member := member
		if condition, has_condition := member.derived_expr.(^ast.Binary_Expr); has_condition do member = condition.left
		theorem := find_procedure(plain_name(member))
		if theorem == nil do theorem = find_helper(plain_name(member))
		if theorem == nil {
			has_unknown = true
			continue
		}
		instance, fits := instance_of(theorem, args)
		fits &&= instance.supported && len(instance.params) == len(args)
		if fits do for arg, i in args {
			_, matches := coerce(arg, instance.params[i].type)
			fits &&= matches
		}
		if !fits do continue
		is_exact := instance == theorem
		for arg, i in args do is_exact &&= instance.params[i].type == (type_f64 if arg.type == type_written else arg.type)
		if is_exact do return theorem
		if found != nil && (!theorem.trusted || !found.trusted || text_of_clauses(found) != text_of_clauses(theorem)) do return nil
		if found == nil do found = theorem
	}
	return found if !has_unknown else nil
}

text_of_clauses :: proc(theorem: ^Theorem) -> string {
	texts: [dynamic]string
	for clause in theorem.spec.clauses do append(&texts, clause.text)
	return strings.join(texts[:], "\n")
}

change_dynamic_array :: proc(call: ^ast.Call_Expr, state: ^State) -> (result: Value, ok: bool) {
	operation := plain_name(call.expr)
	place, is_variable := place_of(call.args[0], state)
	array := value_of_target(state.env[place.variable].value, place.path) if is_variable else {}
	address, is_address := strip_parens(call.args[0]).derived_expr.(^ast.Unary_Expr)
	is_parameter := is_variable && place.variable < len(verifier.theorem.params) && plain_name(call.args[0]) != ""
	if operation == "clear" && is_variable && is_map(array) {
		change_place(state, place, make_struct(array.type, {fresh(state, "nothing", array.record.fields[IS_THERE].type), get_field(array, BELONGS)}), call.pos.line)
		assume(state, has_no_keys(value_of_target(state.env[place.variable].value, place.path))) // it isn't nil then
		return {}, true
	}
	is_pointer := is_variable && lookup(state.env[:], plain_name(call.args[0])) != nil && plain_name(call.args[0]) != state.env[place.variable].name
	if !is_parameter && !is_pointer && (!is_address || address.op.kind != .And) || !is_variable || array.type == nil || !array.is_dynamic do return {}, unsupported(call.pos, "'%s' of anything but a local dynamic array", operation)
	name := state.env[place.variable].name
	numbers: [dynamic]Term
	if operation != "append" do for arg in call.args[1:] do if operation != "inject_at" && operation != "assign_at" || len(numbers) == 0 do append(&numbers, (evaluate_kind(arg, state, .Int) or_return).ast)
	at := numbers[0] if len(numbers) > 0 else int_const(0)
	wants :: proc(state: ^State, call: ^ast.Call_Expr, condition: Term, what: string) { has_to_hold(state, condition, call.pos.line, fmt.tprintf("%s: %s", quoted(call), what)) }
	is_element := and(at_most(int_const(0), at), less(at, array.len))
	one_less := length_if(less(int_const(0), array.len), sub(array.len, int_const(1)))
	one_more :: proc(state: ^State, length: Term) -> Term {
		longer := add(length, int_const(1))
		if is_number(length) do longer = simplified(longer)
		assume(state, is_length(longer))
		return length_if(is_length(longer), longer)
	}
	switch operation {
	case "clear": array.len = int_const(0)
	case "reserve", "shrink": // only the memory
	case "pop":
		has_to_hold(state, less(int_const(0), array.len), call.pos.line, fmt.tprintf("'%s' is empty at this pop", name))
		array.len = one_less
		result = {type = array.type.element, ast = element_at(array.ast, array.len)}
	case "pop_front":
		has_to_hold(state, less(int_const(0), array.len), call.pos.line, fmt.tprintf("'%s' is empty at this pop_front", name))
		result = {type = array.type.element, ast = element_at(array.ast, int_const(0))}
		array.ast, array.len = elements_from(array.ast, int_const(1)), one_less
	case "ordered_remove", "unordered_remove":
		if len(numbers) != 1 do return {}, unsupported(call.pos, "%s", quoted(call))
		wants(state, call, is_element, "the index is out of bounds")
		if operation == "ordered_remove" do array.ast = with_a_gap(state, name, array, at, int_const(1))
		else do array.ast = with_element(array.ast, at, element_at(array.ast, sub(array.len, int_const(1))))
		array.len = one_less
	case "remove_range":
		if len(numbers) != 2 do return {}, unsupported(call.pos, "%s", quoted(call))
		wants(state, call, and(at_most(int_const(0), at), and(at_most(at, numbers[1]), at_most(numbers[1], array.len))), "the range is out of bounds")
		removed := sub(numbers[1], at)
		array.ast = with_a_gap(state, name, array, at, removed)
		array.len = length_if(is_between(removed, {0, 0}), array.len) if removed == int_const(0) else length_if(at_most(removed, array.len), simplified(sub(array.len, removed)))
	case "inject_at", "assign_at":
		if len(call.args) != 3 do return {}, unsupported(call.pos, "%s", quoted(call))
		value := evaluate_as(call.args[2], state, array.type.element, false) or_return
		wants(state, call, and(at_most(int_const(0), at), at_most(at, array.len)), "it is behind the end, and what would be in between isn't supported")
		if operation == "inject_at" do array.ast, array.len = with_a_gap(state, name, array, at, int_const(-1)), one_more(state, array.len)
		else do array.len = if_then_else(less(at, array.len), array.len, one_more(state, array.len))
		array.ast = with_element(array.ast, at, value.ast)
	case "resize":
		if len(numbers) != 1 do return {}, unsupported(call.pos, "%s", quoted(call))
		wants(state, call, and(at_most(int_const(0), at), is_length(at)), "the new length is negative")
		array.ast, array.len = with_zeros(state, name, array, at), length_if(is_length(at), at)
	case "append":
		values := make([]Value, len(call.args) - 1)
		is_rest := call.ellipsis.kind == .Ellipsis // append(&a, ..more)
		for arg, i in call.args[1:] do values[i] = (evaluate(arg, state) or_return) if is_rest else evaluate_as(arg, state, array.type.element, false) or_return
		for value in values {
			if is_rest {
				array = joined_slices(state, name, array, value) or_return
				continue
			}
			array.ast = with_element(array.ast, array.len, value.ast)
			array.len = one_more(state, array.len)
		}
	}
	change_place(state, place, array, call.pos.line)
	forget_places_in(state, place.variable)
	return result, true
}

MOST_MOVED :: 16

// The elements from 'at' on come from 'by' further behind, or from before that if it is less than zero.
with_a_gap :: proc(state: ^State, name: string, array: Value, at, by: Term) -> Term {
	first, first_known := known_number(simplified(at))
	step, step_known := known_number(simplified(by))
	length, length_known := known_number(array.len)
	if first_known && step_known && length_known && length <= MOST_MOVED {
		moved := array.ast
		for i in first..<length + max(-step, 0) do if i + step >= first do moved = with_element(moved, int_const(i), element_at(array.ast, int_const(i + step)))
		return moved
	}
	moved, k := fresh_constant(name, sort_in(array.ast)), fresh_constant("k", int_sort)
	new, old := element_at(moved, k), element_at(array.ast, k)
	assume(state, for_all({k}, {pattern(new)}, equal(new, if_then_else(less(k, at), old, element_at(array.ast, add(k, by))))))
	// The same for who looks at one of the old elements. The ones in the gap are gone.
	if allowed_in_pattern(old) do assume(state, for_all({k}, {pattern(old)}, and(implies(less(k, at), equal(new, old)), implies(at_most(at, sub(k, by)), equal(element_at(moved, sub(k, by)), old)))))
	return moved
}

with_zeros :: proc(state: ^State, name: string, array: Value, length: Term) -> Term {
	nothing := zero(array.type.element).ast
	before, before_known := known_number(array.len)
	after, after_known := known_number(simplified(length))
	if before_known && after_known && after - before <= MOST_MOVED {
		longer := array.ast
		for i in before..<after do longer = with_element(longer, int_const(i), nothing)
		return longer
	}
	longer, k := fresh_constant(name, sort_in(array.ast)), fresh_constant("k", int_sort)
	new, old := element_at(longer, k), element_at(array.ast, k)
	is_new := and(at_most(array.len, k), less(k, length))
	assume(state, for_all({k}, {pattern(new)}, equal(new, if_then_else(is_new, nothing, old))))
	if allowed_in_pattern(old) do assume(state, for_all({k}, {pattern(old)}, implies(not(is_new), equal(new, old))))
	return longer
}

// What append(&a, ..more) makes of a
joined_slices :: proc(state: ^State, name: string, before, more: Value) -> (joined: Value, ok: bool) {
	if more.kind != .Slice || more.type.element != before.type.element do return
	longer := add(before.len, more.len)
	assume(state, is_length(longer))
	joined = before
	joined.len = length_if(is_length(longer), longer)
	joined.ast = more.ast
	if before.len == int_const(0) do return joined, true
	joined.ast = fresh_constant(name, sort_of(before.type))
	k := fresh_constant("k", int_sort)
	for part in ([2][2]Value{{before, int_value(int_const(0))}, {more, int_value(before.len)}}) {
		old, new := element_at(part[0].ast, k), element_at(joined.ast, add(part[1].ast, k))
		assume(state, for_all({k}, {pattern(old)}, implies(and(at_most(int_const(0), k), less(k, part[0].len)), equal(new, old))))
	}
	new, i := element_at(joined.ast, k), sub(k, before.len)
	assume(state, for_all({k}, {pattern(new)}, equal(new, if_then_else(less(k, before.len), element_at(before.ast, k), element_at(more.ast, i)))))
	return joined, true
}

name_behind :: proc(expression: ^ast.Expr) -> string {
	if expression == nil do return ""
	#partial switch e in strip_parens(expression).derived_expr {
	case ^ast.Ident: return e.name
	case ^ast.Unary_Expr: return name_behind(e.expr) if e.op.kind == .And else ""
	case ^ast.Slice_Expr: return name_behind(e.expr)
	case ^ast.Call_Expr:
		if _, is_type := strip_parens(e.expr).derived_expr.(^ast.Array_Type); is_type && len(e.args) == 1 do return name_behind(e.args[0])
	}
	return ""
}
