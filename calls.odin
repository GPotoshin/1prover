package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"

/*
A call is what the clauses of the procedure say: its requires has to be true, and only its ensures is known afterwards. A procedure without any clauses
is executed where it is called.
*/

// Which procedure of Odin itself this is. The user can have an append() or a max() too.
built_in_called :: proc(call: ^ast.Call_Expr) -> string {
	name := plain_name(call.expr)
	if name == "" do return ""
	// '@builtin' says that it is Odin's own, even when the package that is verified declares it itself: base:runtime has assert
	// and ensure in core_builtin.odin, and their bodies use the context. A file that declares its own 'assert' (test/wrong/own_names
	// does) has no such mark, so that one is still the user's.
	if declaration, _ := declaration_of(name); declaration != nil do return name if is_marked_builtin(declaration) else ""
	return name
}

is_marked_builtin :: proc(declaration: ^ast.Value_Decl) -> bool {
	for attribute in declaration.attributes do for elem in attribute.elems do if plain_name(elem) == "builtin" do return true
	return false
}

// Only the clauses of the called procedure are used, never its body.
execute_call :: proc(call: ^ast.Call_Expr, state: ^State, may_write: bool) -> (result: Value, ok: bool) {
	if is_too_late() do return
	if selector, is_selector := strip_parens(call.expr).derived_expr.(^ast.Selector_Expr); is_selector && plain_name(selector.expr) != "" && lookup(state.env[:], plain_name(selector.expr)) == nil {
		return {}, unsupported(call.pos, "calling '%s.%s', which has no clauses in collections/ or in its package,", plain_name(selector.expr), selector.field.name)
	}
	name := name_of_identifier(call.expr) or_return
	// It stops the program, so after it the condition is true. This is written here as well as in the switch below, because the name can
	// be bound in the environment, and then the switch is not reached at all ('base:runtime' declares both of them itself).
	if name == "assert" || name == "ensure" do if built_in_called(call) == name && len(call.args) > 0 {
		condition := evaluate_outer(call.args[0], state, true) or_return
		if condition.kind != .Bool do return {}, unsupported(call.pos, "%s of %s", name, quoted(call.args[0]))
		if name == "assert" do must_be_true(state, condition.ast, call.pos.line, "the assert fails")
		else do verifier.theorem.may_be_stopped, verifier.cannot_define = true, true
		if name == "ensure" || verifier.defining == nil do assume(state, condition.ast)
		return {}, true
	}
	variable := lookup(state.env[:], name)
	original := find_procedure(name) if variable == nil && built_in_called(call) == "" else nil
	// A builtin is never executed, and it doesn't need to be allowed to write: 'assert' only stops the program.
	if original == nil && variable == nil && len(call.args) > 0 do switch built_in_called(call) {
	case "assert", "ensure": // it stops the program, so after it the condition is true
		condition := evaluate_outer(call.args[0], state, true) or_return
		if condition.kind != .Bool do return {}, unsupported(call.pos, "%s of %s", name, quoted(call.args[0]))
		if name == "assert" do must_be_true(state, condition.ast, call.pos.line, "the assert fails")
		else do verifier.theorem.may_be_stopped, verifier.cannot_define = true, true
		if name == "ensure" || verifier.defining == nil do assume(state, condition.ast)
		return {}, true
	case "append", "pop", "clear": if may_write do return change_dynamic_array(call, state)
	case "copy": if may_write do return copy_elements(call, state)
	case "delete_key": if may_write do return {}, delete_key_of(call, state)
	}
	if original == nil && variable == nil && built_in_called(call) == "new" && len(call.args) == 1 {
		type := read_type(call.args[0], call.pos) or_return
		if type.kind != .Record do return {}, unsupported(call.pos, "new() of anything but a struct")
		return make_struct(type_of_pointer(type.record), fields_of(zero(type))), true
	}
	values := make([]Value, len(call.args))
	has_array_view := false
	for arg, i in call.args {
		// A full array slice is safe as a temporary argument to a read-only
		// call. Keep it out of the environment, where it could become stale.
		if part, slicing := strip_parens(arg).derived_expr.(^ast.Slice_Expr); slicing && part.low == nil && part.high == nil && original != nil {
			if binding := lookup(state.env[:], plain_name(part.expr)); binding != nil && binding.value.kind == .Array {
				a := binding.value
				if a.length > MOST_ROUNDS do return {}, unsupported(arg.pos, "a slice of a large fixed array")
				view := zero(unique_type({kind = .Slice, element = a.element}))
				view.len = int_const(i64(a.length))
				for j in 0..<a.length {
					k := int_const(i64(j))
					item := as_int({type = a.element, ast = element_at(a.ast, k)})
					view.ast = with_element(view.ast, k, item.ast)
				}
				values[i], has_array_view = view, true
				continue
			}
		}
		if name := variable_behind(arg, state); name != "" do values[i] = lookup(state.env[:], name).value
		else do values[i] = evaluate_outer(arg, state, false) or_return
	}
	if original == nil && variable == nil {
		original = find_in_group(name, values)
		// A procedure that Odin marks '@builtin' is not one to execute, whatever its body looks like.
		helper := find_helper(name if original == nil else original.key) if built_in_called(call) == "" else nil
		if helper != nil do return execute_helper(helper, call, values, state, may_write)
	}
	if variable != nil && variable.value.kind == .Procedure {
		original = variable.value.special.(^Theorem) or_else nil
		if original == nil {
			for &value, i in values {
				matches := i < variable.value.length
				if matches do value, matches = coerce(value, variable.value.params[i])
				if !matches do return {}, unsupported(call.pos, "calling '%s' with these arguments", name)
			}
			return apply_value(variable.value, values), len(values) == variable.value.length
		}
	}
	if original == nil do return {}, unsupported(call.pos, "calling '%s', which isn't a procedure with clauses,", name_in_file(name))
	callee, is_supported := instance_of(original, values)
	if !is_supported || !callee.supported do return {}, unsupported(call.pos, "calling '%s'", name)
	if len(call.args) != len(callee.params) || call.ellipsis.kind == .Ellipsis do return {}, unsupported(call.pos, "a call with a different number of arguments")
	if callee.has_result && callee.result.type.kind == .Slice do for param in callee.params {
		if param.type.record != nil && param.type.record.borrows_slices do return {}, unsupported(call.pos, "using a slice borrowed from '%s' as an owned result", param.name)
	}
	if has_array_view {
		escapes := len(callee.changed) > 0
		if callee.has_result do escapes ||= has_inside(callee.result.type, {.Slice, .Pointer, .Union})
		if escapes do return {}, unsupported(call.pos, "a call that can change or retain an array slice")
	}
	if len(callee.changed) > 0 && !may_write do return {}, needs_a_name(call)
	pass_variables(callee, call, values, state) or_return
	args := make([]Binding, len(call.args))
	for arg, i in call.args {
		args[i].name = callee.params[i].name
		fits: bool
		args[i].value, fits = coerce(values[i], callee.params[i].type)
		if !fits do return {}, unsupported(arg.pos, "a value of another type")
		if known := known_constant(callee, callee.params[i]); known != nil && simplified(equal(known, args[i].value.ast)) != true_formula do return {}, unsupported(arg.pos, "a call that isn't what the 'where' says")
		if args[i].value.kind != .Slice do continue
		slice := name_of_slice(arg) or_return
		for other, j in args[:i] {
			needed := callee.disjoint[{other.name, args[i].name}] || needs_separation(callee, other.name, args[i].name)
			if other.value.kind != .Slice || !needed do continue
			if !known_disjoint(state, name_behind(call.args[j]), slice) do return {}, unsupported(call.pos, "calling '%s' with slices that may overlap", name)
		}
	}
	if verifier.defining != nil {
		if callee.declaration == nil || len(callee.changed) > 0 do return
		values := make([]Value, len(args))
		for arg, i in args do values[i] = arg.value
		return apply_procedure(original, values, original == verifier.defining || callee.runs[verifier.defining]), true
	}
	for argument, i in args do for broken in type_invariants(argument.value) {
		must_be_true(state, broken.condition, call.pos.line, fmt.tprintf("the call of %s with this '%s' breaks the %s", name, callee.params[i].name, broken.text))
	}
	args = with_ghosts(args, ghosts_in(state.env[:]))
	before := Scope{theorem = callee, env = args, old = args, known = state.path}
	for clause in callee.spec.clauses {
		if clause.type != .Requires || says_disjoint(clause) do continue
		condition := evaluate_clause(clause, &before) or_return
		must_be_true(state, condition, call.pos.line, fmt.tprintf("the call of %s breaks its '%s'", name, clause.text), verifier.clause_has_facts)
	}
	if may_come_back(original) {
		if verifier.measure == nil {
			if verifier.ending != nil && original.runs[verifier.theorem] do check_endings(state, verifier.ending, arguments_by_role(original, args), original)
			else do verifier.theorem.may_not_end = true
		} else {
			measure: []Term
			for clause in callee.spec.clauses do if clause.type == .Decreases do measure = evaluate_measure(clause.prop, &before) or_return
			if measure == nil do verifier.theorem.may_not_end = true
			else do must_be_smaller(state, measure, verifier.measure, call.pos.line, fmt.tprintf("the call of %s makes nothing smaller", name))
		}
	}
	env := slice.clone(args)
	for &arg, i in env do if callee.changed[arg.name] && arg.value.kind == .Record {
		name := variable_behind(call.args[i], state)
		arg.value = fresh_real(state, name, arg.value.type)
		lookup(state.env[:], name).value = arg.value
	} else if callee.changed[arg.name] {
		slice_name := name_of_slice(call.args[i]) or_return
		before := values[i]
		is_resized := callee.resized[arg.name]
		arg.value = fresh(state, slice_name, arg.value.type, nil if is_resized else arg.value.len)
		slice := &lookup(state.env[:], slice_name).value
		change_part(state, slice, before, arg.value)
		if is_resized do slice.len = arg.value.len
	}
	if callee.has_result && callee.declaration != nil && may_rely_on(original) {
		values := make([]Value, len(callee.params))
		for &value, i in values do value = args[i].value
		result = apply_procedure(original, values, false)
		assume(state, fits_type(result.type, result.ast))
	} else if callee.has_result do result = fresh_real(state, name, callee.result.type)
	assume(state, type_invariant(result))
	change_ghosts(state, callee, env)
	state.abstract = true
	after := Scope{theorem = callee, env = env, old = args, result = new_clone(result), known = state.path}
	for clause in callee.spec.clauses do if clause.type == .Ensures {
		assume(state, evaluate_clause(clause, &after) or_return)
		if clause.prop.type == .Forall && callee.has_result && !verifier.is_small do assume_for_results(state, clause.prop, &after, result)
	}
	add_once(&verifier.theorem.calls, original)
	return result, true
}

// Odin may calculate the parts of an expression in another order than they are written in.
needs_a_name :: proc(call: ^ast.Call_Expr) -> bool {
	return not_verified(call.pos.line, "'%s' changes one of its parameters, so its result needs a name first: value := %s", plain_name(call.expr), quoted(call)[1:len(quoted(call))-1])
}

// p in a procedure that changes what is behind it
is_variable_of_caller :: proc(name: string, state: ^State) -> bool {
	position := lookup_position(state.env[:], name)
	return position >= 0 && position < len(verifier.theorem.params) && verifier.theorem.changed[name] && state.env[position].value.kind == .Record
}

// &x of a struct x, or p if that is somebody's variable
variable_behind :: proc(argument: ^ast.Expr, state: ^State) -> string {
	name := name_behind(argument)
	if name == "" || lookup(state.env[:], name) == nil || lookup(state.env[:], name).value.kind != .Record do return ""
	address, is_address := strip_parens(argument).derived_expr.(^ast.Unary_Expr)
	if is_address do return name if address.op.kind == .And && plain_name(address.expr) == name else ""
	return name if plain_name(argument) == name && is_variable_of_caller(name, state) else ""
}

// Two parameters are never the same variable, and nobody keeps a pointer to one. So a call only changes the variables that it gets.
pass_variables :: proc(callee: ^Theorem, call: ^ast.Call_Expr, values: []Value, state: ^State) -> (ok: bool) {
	for param, i in callee.params {
		name := variable_behind(call.args[i], state)
		if callee.changed[param.name] && param.type.kind == .Record {
			if name == "" do return unsupported(call.args[i].pos, "calling '%s', which changes its '%s', with anything but a pointer to a local struct,", callee.name, param.name)
			for other, j in call.args do if j != i && name_behind(other) == name && values[j].kind != .Slice do return unsupported(call.args[i].pos, "calling '%s' with '%s' twice, when it changes one of them,", callee.name, name)
		} else if name != "" && param.type.kind == .Pointer {
			keeps := callee.has_result && has_inside(callee.result.type, {.Pointer, .Union})
			for other in callee.params do keeps ||= callee.changed[other.name] && has_inside(other.type, {.Pointer, .Union})
			if keeps do return unsupported(call.args[i].pos, "a pointer to '%s' for '%s', which could keep it,", name, callee.name)
			values[i] = pointer_to(values[i]) or_return
		}
	}
	return true
}

// 'forall x: int :: count(result, x) == ...' is most useful for x = result.value, and there is nothing else that says so.
assume_for_results :: proc(state: ^State, clause: ^Ast_Node, scope: ^Scope, result: Value) {
	try :: proc(state: ^State, clause: ^Ast_Node, scope: ^Scope, value: Value, type: ^Type, guard: Term) {
		if value.type == type {
			inner := scope^
			inner.bound = slice.clone_to_dynamic(scope.bound[:])
			append(&inner.bound, Binding{name = first(clause).text, value = value})
			if says, ok := evaluate_node(last(clause), &inner); ok && says.kind == .Bool do assume(state, implies(guard, says.ast))
		}
		is_node := value.kind == .Pointer
		if is_node && guard == true_formula || value.kind == .Record do for _, i in value.record.fields do try(state, clause, scope, get_field(value, i), type, not(is_nil(value)) if is_node else guard)
	}
	variable := first(clause)
	if len(clause.children) != 2 || variable.type_name.name == IN_RANGE do return
	be_quiet()
	keep_type_names()
	verifier.type_names = borrowed_type_names(scope.theorem.type_names)
	if type, ok := named_type(variable, variable.type_name); ok do try(state, clause, scope, result, type, true_formula)
}

may_come_back :: proc(callee: ^Theorem) -> bool {
	reached: [dynamic]^Theorem
	append(&reached, callee)
	for i := 0; i < len(reached); i += 1 {
		if reached[i] == verifier.theorem do return true
		// In r.is_map the selector is a field, not a reference to a
		// procedure called is_map. Imported names were resolved earlier.
		fields: map[^ast.Ident]bool
		for selector in find_all(reached[i].lit.body, ^ast.Selector_Expr) do fields[selector.field] = true
		for ident in find_all(reached[i].lit.body, ^ast.Ident) {
			if fields[ident] do continue
			if theorem := find_procedure(ident.name); theorem != nil && !slice.contains(reached[:], theorem) do append(&reached, theorem)
		}
	}
	return false
}

// Can slices with these elements share memory? Not without a trick like transmute if none of them has an array of the other.
may_overlap :: proc(a, b: ^Type) -> bool {
	has_array_of :: proc(type, element: ^Type) -> bool {
		#partial switch type.kind {
		case .Array: return type.element == element || has_array_of(type.element, element)
		case .Record: for field in type.record.fields do if field.type.kind != .Pointer && has_array_of(field.type, element) do return true
		}
		return false
	}
	return a == b || a.kind == .Unknown || b.kind == .Unknown || has_array_of(a, b) || has_array_of(b, a)
}

known_disjoint :: proc(state: ^State, x, y: string) -> bool {
	if x == y do return false
	nparams := len(verifier.theorem.params)
	if lookup_position(state.env[:], x) >= nparams || lookup_position(state.env[:], y) >= nparams do return true
	if a, b := lookup(state.env[:], x).value, lookup(state.env[:], y).value; a.kind == .Slice && b.kind == .Slice && !may_overlap(a.type.element, b.type.element) do return true
	return verifier.theorem.disjoint[{x, y}]
}

find_helper :: proc(name: string) -> ^Theorem { return verifier.helpers_named[name] }

// It has nothing that says what it does, so it is executed right here. All that it needs has to be true at this call.
execute_helper :: proc(original: ^Theorem, call: ^ast.Call_Expr, values: []Value, state: ^State, may_write: bool) -> (result: Value, ok: bool) {
	theorem := verifier.theorem
	helper, fits := instance_of(original, values)
	reason := ""
	switch {
	case !fits || !helper.supported: reason = "whose parameters aren't supported,"
	case helper.runs[helper] || helper.runs[theorem] || verifier.inlining > 8: reason = "which has no clauses and calls itself again,"
	case len(helper.params) != len(call.args) || call.ellipsis.kind == .Ellipsis: reason = "with a different number of arguments,"
	case len(helper.changed) > 0 && !may_write: return {}, needs_a_name(call)
	}
	if reason != "" do return {}, unsupported(call.pos, "calling '%s', %s", helper.name, reason)
	pass_variables(helper, call, values, state) or_return
	inside := State{path = state.path, abstract = state.abstract}
	for argument, i in call.args {
		value, matches := coerce(values[i], helper.params[i].type)
		if !matches do return {}, unsupported(argument.pos, "a value of another type")
		if value.kind == .Slice do for other, j in call.args[:i] {
			if inside.env[j].value.kind != .Slice || !needs_separation(helper, helper.params[j].name, helper.params[i].name) do continue
			if name_behind(argument) == "" || !known_disjoint(state, name_behind(other), name_behind(argument)) do return {}, unsupported(call.pos, "calling '%s' with slices that may overlap", helper.name)
		}
		append(&inside.env, Binding{name = helper.params[i].name, value = value})
	}
	inside.path = state.path
	append_named_results(&inside, helper)
	append(&inside.env, ..ghosts_in(state.env[:]))
	outer := verifier.running
	verifier.running = {
		theorem = helper, type_names = helper.type_names, inlining = outer.inlining + 1, entry = slice.clone(inside.env[:len(helper.params)]),
		called_from = outer.called_from if outer.called_from != "" else fmt.tprintf("line %d", line_in_file(call.pos.line)),
	}
	body := helper.lit.body.derived_stmt.(^ast.Block_Stmt)
	states: [dynamic]State
	append(&states, inside)
	states, ok = execute_statements(body.stmts, states, body.pos.offset, body.close.offset)
	returned := verifier.returned
	verifier.running = outer
	if !ok {
		if !verifier.is_quiet && verifier.defining == nil do log_line("  %s calls '%s' on line %d, which has no clauses, so it is executed there", theorem.name, helper.name, line_in_file(call.pos.line))
		return
	}
	for used in helper.calls do add_once(&theorem.calls, used)
	for end in states {
		if helper.has_result && !has_named_results(helper) do return {}, false
		append(&returned, Returned{end.path, named_result(helper, end.env[:]) if helper.has_result else {}, end.env[:], end.abstract})
	}
	state.path = false_formula
	#reverse for way, i in returned {
		is_last := i == len(returned) - 1
		state.path = either(way.path, state.path)
		state.abstract ||= way.abstract
		if helper.has_result {
			length := result.len
			if !is_last && way.value.len != nil do length = if_then_else(way.path, way.value.len, length)
			result = way.value if is_last else Value{type = result.type, ast = if_then_else(way.path, way.value.ast, result.ast), len = length}
		}
		for parameter, j in helper.params do if helper.changed[parameter.name] {
			slice := &lookup(state.env[:], name_behind(call.args[j])).value
			changed := slice^
			if changed.kind == .Record do changed = way.env[j].value
			else do change_part(state, &changed, values[j], way.env[j].value)
			slice.ast = changed.ast if is_last else if_then_else(way.path, changed.ast, slice.ast)
			if helper.resized[parameter.name] do slice.len = way.env[j].value.len if is_last else if_then_else(way.path, way.env[j].value.len, slice.len)
		}
		for ghost in ghosts_in(way.env) do if helper.changed_ghosts[ghost.name] {
			outer := &find_ghost(state.env[:], ghost.name).value
			outer.ast = ghost.value.ast if is_last else if_then_else(way.path, ghost.value.ast, outer.ast)
		}
	}
	return result, true
}
