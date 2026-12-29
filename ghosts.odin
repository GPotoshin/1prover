package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"

/*
They only exist in clauses, to count or to remember something that the code doesn't need:

	ghost clock: Zahl      next to the other definitions: every procedure can use and change it
	ghost clock += 1       between two statements, also with = and -= and *=
	ghost before := x      between two statements: a new one, until the end of the block

A procedure changes the global ones that it or what it calls assigns to, and a trusted one those in its ensures. In a State they
are variables with a ghost_type.
*/

read_ghosts :: proc() -> (ok: bool) {
	types := make([]^Type, len(verifier.ghosts))
	for ghost, i in verifier.ghosts {
		types[i] = named_type(ghost.place, ghost.type) or_return
		if types[i].kind == .Slice do return clause_error(ghost.place, "a ghost variable can't be a slice")
	}
	verifier.ghost_types = types
	return true
}

find_changed_ghosts :: proc(theorem: ^Theorem, changes: Changes) -> (is_new: bool) {
	for c in verifier.heap_columns do if c.field != "" && (theorem.trusted || changes.names[c.name]) && !theorem.changed_ghosts[c.name] {
		theorem.changed_ghosts[c.name], is_new = true, true
	}
	for ghost in verifier.ghosts {
		is_changed := changes.names[ghost.name]
		if theorem.trusted do for clause in theorem.spec.clauses do is_changed ||= clause.type == .Ensures && mentions(clause.prop, ghost.name)
		if !is_changed || theorem.changed_ghosts[ghost.name] do continue
		theorem.changed_ghosts[ghost.name] = true
		is_new = true
	}
	return
}

fresh_ghosts :: proc(state: ^State) -> []Binding {
	ghosts := make([]Binding, len(verifier.ghosts) + len(verifier.heap_columns))
	for c, i in verifier.heap_columns do ghosts[len(verifier.ghosts)+i] = {c.name, fresh(state, c.name, c.type), c.type}
	for &ghost, i in ghosts[:len(verifier.ghosts)] do ghost = {verifier.ghosts[i].name, fresh(state, verifier.ghosts[i].name, verifier.ghost_types[i]), verifier.ghost_types[i]}
	return ghosts
}

with_ghosts :: proc(params, ghosts: []Binding) -> []Binding { return slice.concatenate([][]Binding{params, ghosts}) }

ghosts_in :: proc(env: []Binding) -> []Binding {
	ghosts: [dynamic]Binding
	for ghost in verifier.ghosts do if found := find_ghost(env, ghost.name); found != nil do append(&ghosts, found^)
	for c in verifier.heap_columns do if found := find_ghost(env, c.name); found != nil do append(&ghosts, found^)
	return ghosts[:]
}

find_ghost :: proc(env: []Binding, name: string) -> ^Binding {
	#reverse for &binding in env do if binding.ghost_type != nil && binding.name == name do return &binding
	return nil
}

mentions_ghost :: proc(node: ^Ast_Node) -> bool { for ghost in verifier.ghosts do if mentions(node, ghost.name) do return true; return false }

assign_ghost :: proc(clause: Clause, state: ^State) -> (ok: bool) {
	scope := scope_of(state)
	value := evaluate_node(clause.prop, &scope) or_return
	if clause.is_new {
		for other in verifier.ghosts do if other.name == clause.target do return clause_error(clause.prop, "there is a ghost variable '%s' for all procedures", clause.target)
		if value.kind == .Slice || without_type(value) do return clause_error(clause.prop, "a ghost variable can't have this value")
		append(&state.env, Binding{clause.target, value, type_zahl if value.kind == .Int else value.type})
		return true
	}
	variable := lookup(state.env[:], clause.target)
	if variable == nil || variable.ghost_type == nil do return clause_error(clause.prop, "there is no ghost variable '%s' here, 'ghost %s: Zahl' next to the definitions makes one", clause.target, clause.target)
	fitting, fits := coerce(value, variable.value.type)
	if !fits do return clause_error(clause.prop, "'%s' has another type", clause.target)
	limits := fits_type(variable.ghost_type, fitting.ast)
	must_be_true(state, limits, clause.line, fmt.tprintf("the value of '%s' doesn't fit in its type", clause.text))
	assume(state, limits)
	variable.value.ast = fitting.ast
	return true
}

change_ghosts :: proc(state: ^State, callee: ^Theorem, env: []Binding) {
	for c in verifier.heap_columns do if callee.changed_ghosts[c.name] && verifier.defining == nil {
		value := fresh(state, c.name, c.type)
		find_ghost(state.env[:], c.name).value = value
		find_ghost(env, c.name).value = value
	}
	for ghost, i in verifier.ghosts do if callee.changed_ghosts[ghost.name] && verifier.defining == nil {
		value := fresh(state, ghost.name, verifier.ghost_types[i])
		find_ghost(state.env[:], ghost.name).value = value
		find_ghost(env, ghost.name).value = value
	}
}

/*
SEVERAL RESULTS

They are the fields of a struct that only exists for that procedure. In an ensures they have their names, or result0,
result1 and so on if they don't have one.
*/

read_results :: proc(theorem: ^Theorem, list: ^ast.Field_List) -> (ok: bool) {
	results: [dynamic]Param
	for field in list.list {
		if field.default_value != nil do return unsupported(field.pos, "a default result")
		type := read_type(field.type, field.pos) or_return
		if type.kind == .Procedure || type.kind == .Array && has_struct(type.element) do return unsupported(field.pos, "returning this together with something else")
		for name in field.names do append(&results, Param{name_of_identifier(name) or_return, type})
		if len(field.names) == 0 do append(&results, Param{"_", type})
	}
	for &result, i in results do if result.name == "_" || result.name == "" do result.name = fmt.aprintf("result%d", i)
	else do theorem.has_names = true
	theorem.results = slice.clone(results[:])
	for result in theorem.results do if result.type.kind == .Slice do append(&results, Param{length_name(result.name), type_int})
	theorem.has_result = true
	theorem.result.type = type_of_record(new_clone(Record{name = fmt.aprintf("results of %s", theorem.name), fields = results[:], complete = true, has_results = true}))
	return true
}

number_of_named_results :: proc(theorem: ^Theorem) -> int { return len(theorem.results) if theorem.has_names else int(theorem.result.name != "") }
has_named_results :: proc(theorem: ^Theorem) -> bool { return number_of_named_results(theorem) > 0 }

append_named_results :: proc(state: ^State, theorem: ^Theorem) {
	if theorem.has_names do for result in theorem.results do append(&state.env, Binding{name = result.name, value = zero(result.type)})
	else if theorem.result.name != "" do append(&state.env, Binding{name = theorem.result.name, value = zero(theorem.result.type)})
}

named_result :: proc(theorem: ^Theorem, env: []Binding) -> Value {
	first := len(theorem.params)
	if !theorem.has_names do return env[first].value
	values := make([]Value, len(theorem.results))
	for &value, i in values do value = env[first + i].value
	return make_struct(theorem.result.type, values)
}

ANY_NUMBER :: -1

evaluate_results :: proc(expression: ^ast.Expr, state: ^State, count: int, may_write := true) -> (values: []Value, ok: bool) {
	if call, is_call := strip_parens(expression).derived_expr.(^ast.Call_Expr); is_call && (count == 2 || count == ANY_NUMBER) && len(call.args) == 2 {
		switch intrinsic_name(call, state) {
		case "overflow_add": return evaluate_overflow(call, state, .Add)
		case "overflow_sub": return evaluate_overflow(call, state, .Sub)
		case "overflow_mul": return evaluate_overflow(call, state, .Mul)
		}
	}
	if is_exit(expression) {
		all := evaluate_results(without_exit(expression), state, count + 1 if count != ANY_NUMBER else count, may_write) or_return
		status := all[len(all)-1]
		fine, is_known := is_fine(status)
		if !is_known do return {}, unsupported(expression.pos, "%s with this kind of last result", quoted(expression))
		append(&verifier.exits, Exit{strip_parens(expression), fork(state, not(fine)), status})
		assume(state, fine)
		return all[:len(all)-1], true
	}
	if assertion, is_assertion := strip_parens(expression).derived_expr.(^ast.Type_Assertion); is_assertion && count == 2 {
		value, is_there := read_variant(assertion, state) or_return
		values = make([]Value, 2)
		values[1] = bool_value(is_there)
		values[0] = choose(values[1], value, zero(value.type)) or_return
		return values, true
	}
	if element, is_element := strip_parens(expression).derived_expr.(^ast.Index_Expr); is_element && count == 2 {
		if whole, is_one := map_in_code(element.expr, state) or_return; is_one {
			key := key_in_code(element.index, state) or_return
			return slice.clone([]Value{element_of_map(whole, key), bool_value(is_key(whole, key))}), true
		}
	}
	joined := evaluate_outer(expression, state, may_write) or_return
	values = fields_of(joined) if joined.kind == .Record && joined.record.has_results else slice.clone([]Value{joined})
	return values, count == ANY_NUMBER || len(values) == count || unsupported(expression.pos, "a different number of names and results")
}

/*
INVARIANTS OF A TYPE

An @Verif comment above a struct can have invariants about its fields. They are true for every parameter of that type,
and have to be true for every result and every argument of a call. In between a variable can break them. They also hold
for a struct in a struct, but nothing is said about the elements of a slice, or about what a pointer points to.
*/

Broken_Invariant :: struct {
	condition: Term,
	text: string,
}

has_type_invariant :: proc(type: ^Type) -> bool {
	if type.kind != .Record do return false
	for invariant in verifier.type_invariants do if invariant.name == type.record.declared_name do return true
	for field in type.record.fields do if has_type_invariant(field.type) do return true
	return false
}

type_invariants :: proc(value: Value) -> []Broken_Invariant {
	if value.type == nil || !has_type_invariant(value.type) do return nil
	found: [dynamic]Broken_Invariant
	names := make([]Binding, len(value.record.fields) + 1)
	names[0] = {name = "it", value = value}
	fields := names[1:]
	for field, i in fields_of(value) do fields[i] = {name = value.record.fields[i].name, value = field}
	theorem := new(Theorem)
	theorem.type_names = borrowed_type_names(value.record.type_names) // a copy: a shared map header is a use-after-free when either side grows
	scope := Scope{theorem = theorem, env = names}
	for invariant in verifier.type_invariants do if invariant.name == value.record.declared_name do for clause in invariant.clauses {
		condition, ok := evaluate_clause(clause, &scope)
		append(&found, Broken_Invariant{condition if ok else false_formula, fmt.tprintf("'%s' of %s", clause.text, invariant.name)})
	}
	for field in fields do append(&found, ..type_invariants(field.value))
	return found[:]
}

type_invariant :: proc(value: Value) -> Term {
	all := true_formula
	for part in type_invariants(value) do all = and(all, part.condition)
	return all
}
