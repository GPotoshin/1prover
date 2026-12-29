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
	if type.results == nil || len(type.results.list) != 1 || len(type.results.list[0].names) > 1 do return nil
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
	return {type = type, ast = true_formula, special = function(fmt.tprintf("%s!proc", unique), sorts[:], sort_of(type.element))}
}

is_same_procedure :: proc(a, b: Value) -> bool {
	return (a.special.(^Theorem) or_else nil) == (b.special.(^Theorem) or_else nil) && (a.special.(^z3.Func_Decl) or_else nil) == (b.special.(^z3.Func_Decl) or_else nil)
}

apply_value :: proc(value: Value, args: []Value, closed := false) -> Value {
	if theorem, is_known := value.special.(^Theorem); is_known do return apply_procedure(theorem, args, closed, they_fit = true)
	result := Value{type = value.type.element, ast = apply(value.special.(^z3.Func_Decl), ..procedure_arguments(args))}
	append(&verifier.applied, result.ast)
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
	name := name_behind(call.args[0])
	address, is_address := strip_parens(call.args[0]).derived_expr.(^ast.Unary_Expr)
	variable := lookup(state.env[:], name)
	is_parameter := variable != nil && plain_name(call.args[0]) == name
	if !is_parameter && (!is_address || address.op.kind != .And || plain_name(address.expr) == "") || variable == nil || !variable.value.is_dynamic do return {}, unsupported(call.pos, "'%s' of anything but a local dynamic array", operation)
	switch operation {
	case "clear": variable.value.len = int_const(0)
	case "pop":
		has_to_hold(state, less(int_const(0), variable.value.len), call.pos.line, fmt.tprintf("'%s' is empty at this pop", name))
		variable.value.len = length_if(less(int_const(0), variable.value.len), sub(variable.value.len, int_const(1)))
		result = {type = variable.value.type.element, ast = element_at(variable.value.ast, variable.value.len)}
	case "append":
		for arg in call.args[1:] {
			if call.ellipsis.kind == .Ellipsis { // append(&a, ..more)
				more := evaluate(arg, state) or_return
				variable = lookup(state.env[:], name)
				variable.value = joined_slices(state, name, variable.value, more) or_return
				continue
			}
			value := evaluate_as(arg, state, variable.value.type.element, false) or_return
			variable = lookup(state.env[:], name)
			variable.value.ast = with_element(variable.value.ast, variable.value.len, value.ast)
			is_known := is_number(variable.value.len)
			longer := add(variable.value.len, int_const(1))
			if is_known do longer = simplified(longer)
			assume(state, is_length(longer))
			variable.value.len = length_if(is_length(longer), longer)
		}
	}
	return result, true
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
