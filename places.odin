package main

import "core:fmt"
import "core:odin/ast"

/*
p := &x, s := a[1:4] and 'using v' copy nothing. They are another name for a place that a variable has already:

	p := &grid[y].x		the variable grid, in there the element y, and in that one the field x
	s := a[1:4]		the variable a, its elements from 1 on
	using v			x is the field x of the variable v

So p^ = 1 is a change of grid, and after each change of a variable all other names for something in it get their value again, see
change_place(). Nobody has to ask then how old a value is.

That only works while everybody knows what the name stands for. So such a pointer can be read, written, passed on and given another name, but
it can't get into a struct, and it can't be returned, unless it is the only one to something new.
*/

Place :: struct {
	variable: int, // where it is in the environment. Before the name for it, so that it never is gone earlier.
	path:     []Step,
	low:      Term, // where a slice begins in there, or nil if it isn't one
	is_name:  bool, // the value itself, and not a pointer to it
	is_new:   bool, // nobody else has it, like new(T)
}

NEW :: "#new"

// The value that a place has now, as what the name for it is: a pointer, a slice or the value itself
value_there :: proc(env: []Binding, place: ^Place, length: Term) -> (value: Value) {
	whole := value_of_target(env[place.variable].value, place.path)
	switch {
	case place.is_name:    value = whole
	case place.low != nil: value = part_of_slice(as_slice(whole), place.low, add(place.low, length)); value.len = length
	case:                  value = pointer_to(whole) or_else {}
	}
	value.special = place
	return
}

as_slice :: proc(value: Value) -> Value {
	if value.kind != .Array do return value
	return {type = unique_type({kind = .Slice, element = value.type.element}), ast = value.ast, len = int_const(i64(value.length)), is_loose = true}
}

// For what is evaluated a slice is what it always is, and where it begins is a number.
as_expression :: proc(value: Value) -> Value {
	place, is_place := value.special.(^Place)
	if !is_place do return value
	value := value
	value.special = place.low if place.low != nil else nil
	return value
}

change_variable :: proc(state: ^State, position: int, value: Value) {
	state.env[position].value = value
	tell_the_others(state, position)
}

// 'written' is what of it is written, if that isn't all of it.
change_place :: proc(state: ^State, place: Place, value: Value, line: int, written: ..Region) {
	if len(written) == 0 do must_be_allowed(state, in_place(place), line)
	for region in written do must_be_allowed(state, region, line)
	whole := state.env[place.variable].value
	value := value
	if inside := value_of_target(whole, place.path); inside.kind == .Array && value.kind == .Slice do value = {type = inside.type, ast = value.ast}
	change_variable(state, place.variable, with_change(whole, place.path, value))
}

tell_the_others :: proc(state: ^State, position: int) {
	for &binding, i in state.env do if place, is_place := binding.value.special.(^Place); is_place && i > position && place.variable == position {
		binding.value = value_there(state.env[:], place, binding.value.len)
	}
}

// After an append() or a new slice in the same variable nobody knows if it still is the same memory.
forget_places_in :: proc(state: ^State, position: int) {
	for &binding, i in state.env do if place, is_place := binding.value.special.(^Place); is_place && i > position && place.variable == position && (len(place.path) > 0 || place.low != nil) {
		binding.value = fresh(state, binding.name, binding.value.type, binding.value.len)
		binding.value.special = &gone
	}
}

gone := Place{variable = -1}
is_gone :: proc(value: Value) -> bool { place, is_place := value.special.(^Place); return is_place && place.variable < 0 }

// What an expression stands for, if it is a variable or a part of one. Whoever evaluates it says what has to hold for that.
place_of :: proc(expression: ^ast.Expr, state: ^State) -> (place: Place, ok: bool) {
	be_quiet()
	#partial switch e in strip_parens(expression).derived_expr {
	case ^ast.Ident:
		position := lookup_position(state.env[:], e.name)
		if position < 0 || state.env[position].ghost_type != nil do return
		known, is_other := state.env[position].value.special.(^Place)
		return known^ if is_other else {variable = position}, !is_other || known.variable >= 0
	case ^ast.Unary_Expr:
		if e.op.kind != .And do return
		if other := lookup(state.env[:], plain_name(e.expr)); other != nil do if known, is_other := other.value.special.(^Place); is_other && !known.is_name do return // a pointer to a pointer
		return place_of(e.expr, state)
	case ^ast.Deref_Expr: return place_of(e.expr, state)
	case ^ast.Call_Expr:
		_, is_type := strip_parens(e.expr).derived_expr.(^ast.Array_Type)
		if is_type && len(e.args) == 1 do return place_of(e.args[0], state)
	case ^ast.Slice_Expr:
		place = place_of(e.expr, state) or_return
		low := int_value(int_const(0)) if e.low == nil else evaluate_kind(e.low, state, .Int) or_return
		place.low = low.ast if place.low == nil else simplified(add(place.low, low.ast))
		place.is_name, place.is_new = false, false
		return place, true
	case ^ast.Index_Expr:
		place = place_of(e.expr, state) or_return
		whole := value_of_target(state.env[place.variable].value, place.path)
		if whole.kind != .Array && whole.kind != .Slice do return
		index := position_in(whole.type, evaluate(e.index, state) or_return) or_return
		return inside_of(place, {index = index if place.low == nil else add(place.low, index)}), true
	case ^ast.Selector_Expr:
		place = place_of(e.expr, state) or_return
		whole := value_of_target(state.env[place.variable].value, place.path)
		if at, one := component_named(whole.type, e.field.name); one do return inside_of(place, {index = int_const(i64(at))}), true
		if whole.kind != .Record do return // everything behind a pointer stays as it is
		if owner := promoted_by(whole.record, e.field.name); owner >= 0 {
			place = inside_of(place, {field = owner})
			whole = get_field(whole, owner)
			if whole.kind != .Record do return
		}
		field := find_field(whole.record, e.field.name)
		return inside_of(place, {field = field}), field >= 0
	}
	return
}

inside_of :: proc(place: Place, step: Step) -> Place {
	path := make([]Step, len(place.path) + 1)
	copy(path, place.path)
	path[len(place.path)] = step
	return {variable = place.variable, path = path, is_new = place.is_new}
}

// Is it a pointer to something that a variable has? p, &x and &a[i].x are, and what is behind it is at this place.
pointed_at :: proc(expression: ^ast.Expr, state: ^State) -> (place: Place, ok: bool) {
	address, is_address := strip_parens(expression).derived_expr.(^ast.Unary_Expr)
	if is_address && address.op.kind == .And do place = place_of(address, state) or_return
	else {
		name := plain_name(expression)
		position := lookup_position(state.env[:], name)
		if name == "" || position < 0 do return
		known, is_other := state.env[position].value.special.(^Place)
		if !(is_other && !known.is_name && known.low == nil && known.variable >= 0) && !is_variable_of_caller(name, state) do return
		place = known^ if is_other else Place{variable = position}
	}
	return place, value_of_target(state.env[place.variable].value, place.path).kind != .Slice
}

// p := &x, q := p, s := a[1:4], s := a. Everything that has to hold for them is said here.
another_name :: proc(name: string, expression: ^ast.Expr, state: ^State) -> (value: Value, is_one, ok: bool) {
	source := strip_parens(expression)
	place: Place
	#partial switch e in source.derived_expr {
	case ^ast.Unary_Expr:
		if e.op.kind != .And do return {}, false, true
		if _, is_literal := strip_parens(e.expr).derived_expr.(^ast.Comp_Lit); is_literal do return new_place(evaluate(e.expr, state) or_return, state), true, true
		inside := evaluate(e.expr, state) or_return
		if inside.kind == .Slice && !inside.is_dynamic do return {}, false, true
		is_variable: bool
		if place, is_variable = place_of(e.expr, state); !is_variable { // behind a pointer to something that nobody changes
			value, ok = pointer_to(inside)
			return value, true, ok || unsupported(e.pos, "%s", quoted(e))
		}
		if first := state.env[place.variable]; place.variable < len(verifier.theorem.params) && first.value.kind != .Slice && !verifier.theorem.changed[first.name] do return {}, false, unsupported(e.pos, "the address of a parameter")
		place.is_name = inside.kind == .Slice // a pointer to a dynamic array is used like the array
	case ^ast.Call_Expr:
		// If somebody changes what is behind it then it is a variable, and else a value like all others.
		built_in := built_in_called(e)
		if built_in != "new" && built_in != "new_clone" || len(e.args) < 1 || verifier.theorem.lit == nil || !writes_through(verifier.theorem.lit, name) do return {}, false, true
		inside := zero(read_type(e.args[0], e.pos) or_return) if built_in == "new" else evaluate(e.args[0], state) or_return
		return new_place(with_default_type(inside, e.args[0]) or_return, state), true, true
	case ^ast.Ident:
		variable := lookup(state.env[:], e.name)
		if variable == nil || variable.ghost_type != nil do return {}, false, true
		if known, is_other := variable.value.special.(^Place); is_other && !known.is_name {
			if known.variable < 0 do return {}, false, unsupported(e.pos, ABOUT_GONE, e.name)
			return variable.value, true, true
		}
		place = place_of(e, state) or_return
		is_slice := variable.value.kind == .Slice && !variable.value.is_dynamic && !variable.value.is_loose
		if !is_slice && !is_variable_of_caller(e.name, state) do return {}, false, true
		if is_slice do place.low = int_const(0)
		return named_place(place, state, variable.value.len), true, true
	case ^ast.Slice_Expr:
		is_variable: bool
		place, is_variable = place_of(e, state)
		whole := value_of_target(state.env[place.variable].value, place.path) if is_variable else {}
		if !is_variable || whole.kind != .Array && whole.kind != .Slice || whole.is_loose do return {}, false, true
		part := evaluate(e, state) or_return
		return named_place(place, state, part.len), true, true
	case: return {}, false, true
	}
	return named_place(place, state), true, true
}

ABOUT_GONE :: "'%s', which may point to memory that isn't used any more,"

named_place :: proc(place: Place, state: ^State, length: Term = nil) -> Value {
	return value_there(state.env[:], new_clone(place), length)
}

new_place :: proc(value: Value, state: ^State) -> Value {
	append(&state.env, Binding{name = NEW, value = value})
	return named_place({variable = len(state.env) - 1, is_new = true}, state)
}

// Only for reading what is behind it, or for asking if it is nil
evaluate_pointer :: proc(expression: ^ast.Expr, state: ^State) -> (value: Value, ok: bool) {
	if place, is_place := pointed_at(expression, state); is_place && plain_name(expression) != "" && !is_variable_of_caller(plain_name(expression), state) {
		value = value_there(state.env[:], &place, nil)
		value.special = nil
		return value, true
	}
	return evaluate(expression, state)
}

// Can both be the same variable? Two elements are different if their numbers are, and that has to be proved.
must_be_apart :: proc(state: ^State, a, b: Place, line: int, what: string) -> (ok: bool) {
	if a.variable != b.variable do return true
	different := false_formula
	for i in 0..<min(len(a.path), len(b.path)) {
		x, y := a.path[i], b.path[i]
		if (x.index == nil) != (y.index == nil) do return
		if x.index == nil && x.field != y.field do return true
		if x.index != nil do different = or(different, not(equal(x.index, y.index)))
	}
	if different == false_formula do return
	must_be_true(state, different, line, step(what))
	return true
}

/*
WHO CAN CHANGE WHAT

A loop or a call forgets what it may change, and that is decided by the names in the code. So this has to know for which variables another name
could stand. It can say too much, never too little.
*/

Other_Name :: struct {
	name, of: string,
	is_copy:  bool, // x := y is only another name for y if y is a pointer or a slice
}

other_names :: proc(lit: ^ast.Proc_Lit) -> []Other_Name {
	if known, is_known := verifier.other_names[lit]; is_known do return known
	found: [dynamic]Other_Name
	add :: proc(found: ^[dynamic]Other_Name, name, value: ^ast.Expr) {
		if plain_name(name) == "" || plain_name(name) == "_" do return
		source := strip_parens(value)
		_, is_part := source.derived_expr.(^ast.Slice_Expr)
		address, is_address := source.derived_expr.(^ast.Unary_Expr)
		is_address &&= address.op.kind == .And
		if of := root_name(source); of != "" && (is_part || is_address || plain_name(source) != "" || is_transmuted(source)) do append(found, Other_Name{plain_name(name), of, plain_name(source) != ""})
	}
	if lit != nil && lit.body != nil do for node in nodes_in(lit.body) do #partial switch n in node.derived {
	case ^ast.Value_Decl:  if len(n.names) == len(n.values) do for name, i in n.names do add(&found, name, n.values[i])
	case ^ast.Assign_Stmt: if len(n.lhs) == len(n.rhs) do for name, i in n.lhs do add(&found, name, n.rhs[i])
	case ^ast.Range_Stmt: for value in n.vals do if reference, is_reference := value.derived_expr.(^ast.Unary_Expr); is_reference && root_name(n.expr) != "" {
		append(&found, Other_Name{plain_name(reference.expr), root_name(n.expr), false})
	}
	}
	verifier.other_names[lit] = found[:]
	return found[:]
}

// a in &a[i].x and in a[1:4]
root_name :: proc(expression: ^ast.Expr) -> string {
	if expression == nil do return ""
	#partial switch e in strip_parens(expression).derived_expr {
	case ^ast.Ident:         return e.name
	case ^ast.Unary_Expr:    return root_name(e.expr) if e.op.kind == .And else ""
	case ^ast.Slice_Expr:    return root_name(e.expr)
	case ^ast.Index_Expr:    return root_name(e.expr)
	case ^ast.Selector_Expr: return root_name(e.expr)
	case ^ast.Deref_Expr:    return root_name(e.expr)
	case ^ast.Type_Cast:     return root_name(e.expr)
	case ^ast.Call_Expr:     return name_behind(e)
	}
	return ""
}

follow_other_names :: proc(changes: ^Changes, except := "") {
	for again := true; again; {
		again = false
		for other in other_names(verifier.theorem.lit) if verifier.theorem != nil else nil {
			if other.name == except || !changes.names[other.name] && !changes.elements[other.name] && !changes.through[other.name] do continue
			if other.is_copy {
				again ||= !changes.through[other.of]
				changes.through[other.of] = true
				continue
			}
			again ||= !changes.by_another_name[other.of]
			changes.names[other.of], changes.elements[other.of], changes.is_whole[other.of], changes.by_another_name[other.of] = true, true, true, true
			if changes.lengths[other.name] do changes.lengths[other.of] = true
		}
	}
}

// Two ways through the code are only one again if the names stand for the same in both.
is_same_place :: proc(a, b: Value) -> bool {
	x, x_is_one := a.special.(^Place)
	y, y_is_one := b.special.(^Place)
	if !x_is_one && !y_is_one do return true
	if x_is_one != y_is_one || x.variable != y.variable || x.low != y.low || x.is_name != y.is_name || x.is_new != y.is_new || len(x.path) != len(y.path) do return false
	for step, i in x.path do if step != y.path[i] do return false
	return true
}

loop_map_position :: proc(state: State) -> int {
	known := lookup(state.env[:], "#map")
	if known == nil do return -1
	place, is_place := known.value.special.(^Place)
	return place.variable if is_place else -1
}

// The names that are there before a loop say it exactly: p in there can stand for something that has no name, or whose name means something else by now.
add_what_is_behind :: proc(changes: ^Changes, env: []Binding) {
	for binding in env do if place, is_place := binding.value.special.(^Place); is_place && place.variable >= 0 {
		name := binding.name
		if !changes.names[name] && !changes.elements[name] && !changes.through[name] do continue
		of := env[place.variable].name
		changes.behind[place.variable] = true
		changes.names[of], changes.elements[of], changes.is_whole[of], changes.by_another_name[of] = true, true, true, true
		if changes.lengths[name] do changes.lengths[of] = true
	}
}

is_reassigned :: proc(node: ^ast.Node, name: string) -> bool {
	for assignment in find_all(node, ^ast.Assign_Stmt) do for target in assignment.lhs do if plain_name(target) == name do return true
	return false
}

// Whoever gets x, &x, &x.y, &x[i] or x.y[1:] can change x, or what is behind it if it is a pointer.
is_same_place_as :: proc(argument: ^ast.Expr, name: string) -> bool {
	if argument == nil || name == "" || root_name(argument) != name do return false
	#partial switch e in strip_parens(argument).derived_expr {
	case ^ast.Ident, ^ast.Slice_Expr, ^ast.Type_Cast, ^ast.Call_Expr: return true
	case ^ast.Unary_Expr: return e.op.kind == .And
	}
	return false
}

// using v and using E: the fields or the members get names of their own.
use_fields :: proc(used: ^ast.Expr, state: ^State) -> (ok: bool) {
	if enumeration := read_enum(plain_name(used)); enumeration != nil && lookup(state.env[:], plain_name(used)) == nil {
		for member in enumeration.members do append(&state.env, Binding{name = member, value = enum_value(enumeration, member) or_return})
		return true
	}
	whole := evaluate_pointer(used, state) or_return
	place, is_variable := place_of(used, state)
	if whole.kind == .Pointer {
		has_to_hold(state, not(is_nil(whole)), used.pos.line, fmt.tprintf("the pointer %s is nil", quoted(used)))
		whole = behind(whole)
	}
	if whole.kind != .Record do return unsupported(used.pos, "'using %s'", code_of(used))
	for field, i in whole.record.fields {
		value := get_field(whole, i)
		if is_variable {
			inside := inside_of(place, {field = i})
			inside.is_name = true
			value = named_place(inside, state)
		}
		append(&state.env, Binding{name = field.name, value = value})
	}
	return true
}

// Is there a change of something that isn't declared anywhere in here? Then it is a field, after a 'using'.
changes_unknown_names :: proc(lit: ^ast.Proc_Lit) -> bool {
	is_unknown :: proc(lit: ^ast.Proc_Lit, name: string) -> bool { return name != "" && name != "_" && count_declarations(lit, name) == 0 }
	for node in nodes_in(lit.body) do #partial switch n in node.derived {
	case ^ast.Assign_Stmt: for lhs in n.lhs do if is_unknown(lit, root_name(lhs)) do return true
	case ^ast.Unary_Expr:  if n.op.kind == .And && is_unknown(lit, root_name(n.expr)) do return true
	case ^ast.Slice_Expr:  if is_unknown(lit, root_name(n.expr)) do return true
	}
	return false
}
