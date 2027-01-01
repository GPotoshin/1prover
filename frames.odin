package main

import "core:slice"
import "z3"

/*
After a[i] = x it is clear that sum(a, i) is still the same, because it only looks at the elements before i. For Z3 that would be a
proof by induction. So if everything that a recursive pred reads from an array is before one of its parameters, or not before
it, then that is a fact about it, by induction over its decreases:

	n <= i ==> sum(a[i := x], n) == sum(a, n)
*/

Frame :: struct {
	array, limit: int,
	is_before: bool,
}

// Nothing overflows if the limit is this far from the ends of int.
MOST_STEPS :: 1000

find_frames :: proc(pred: ^Pred) {
	body := with_bodies_of_preds(pred.body)
	for type, array in pred.param_types[:len(pred.params) - len(pred.columns)] do if type.kind == .Map {
		for limit_type, limit in pred.param_types do if limit_type.kind == .Int do for is_before in ([2]bool{true, false}) {
			frame := Frame{array, limit, is_before}
			if !is_frame(pred, body, frame) do continue
			append(&pred.frames, frame)
			for declaration in versions_of(pred) do append(&verifier.definitions_of_preds, says_frame(pred, frame, declaration))
		}
	}
}

says_frame :: proc(pred: ^Pred, frame: Frame, declaration: ^z3.Func_Decl) -> Term {
	variables: [dynamic]Term
	for type, i in pred.param_types do append(&variables, fresh_constant(pred.params[i], sort_of(type)))
	args := slice.clone(variables[:])
	at, element := fresh_constant("at", int_sort), fresh_constant("element", sort_of(pred.param_types[frame.array].element))
	append(&variables, at, element)
	before := apply(declaration, ..args)
	limit := args[frame.limit]
	args[frame.array] = with_element(args[frame.array], at, element)
	after := apply(declaration, ..args)
	limits := limits_of(type_int)
	is_outside := and(at_most(limit, at), less(big_number(limits.low + MOST_STEPS), limit)) if frame.is_before else and(less(at, limit), less(limit, big_number(limits.high - MOST_STEPS)))
	return for_all(variables[:], {pattern(after)}, implies(is_outside, equal(after, before)))
}

is_frame :: proc(pred: ^Pred, body: ^Ast_Node, frame: Frame) -> bool {
	Search :: struct {
		pred: ^Pred,
		using frame: Frame,
		ranges: [dynamic]^Ast_Node,
	}
	is_name :: proc(node: ^Ast_Node, name: string) -> bool {
		if is_call_of_len(node) do return length_name(first(node).text) == name
		return node.type == .Ident && node.id == .None && node.text == name
	}
	is_call_of_len :: proc(node: ^Ast_Node) -> bool { return node.type == .Func && node.text == "len" && len(node.children) == 1 && first(node).type == .Ident }
	// The length of a slice isn't in the call, see find_groups().
	argument_of :: proc(node: ^Ast_Node, pred: ^Pred, i: int) -> ^Ast_Node {
		return node.children[i] if i < len(node.children) else make_node(.Func, node.line, "len", node.children[pred.lengths[i - len(node.children)]])
	}
	// How far is it from the limit? If the limit is n: it is at most n + offset, or at least that.
	offset_of :: proc(search: ^Search, node: ^Ast_Node) -> (offset: int, ok: bool) {
		if is_name(node, search.pred.params[search.limit]) do return 0, true
		if node.type == .Ident do #reverse for variable in search.ranges do if variable.text == node.text {
			if !search.is_before do return offset_of(search, variable.children[0])
			offset = offset_of(search, variable.children[1]) or_return
			return offset if .Inclusive in variable.traversal_flags else offset - 1, true
		}
		if (node.id == .Plus || node.id == .Minus) && len(node.children) == 2 {
			if node.children[1].type != .Int do return
			step := int_literal(node.children[1].text) or_return
			amount := int(known_number(step.ast) or_return)
			if amount < 0 || amount > MOST_STEPS do return
			is_away := (node.id == .Minus) == search.is_before
			if is_away && !is_name(first(node), search.pred.params[search.limit]) do return
			offset = offset_of(search, first(node)) or_return
			return offset - amount if node.id == .Minus else offset + amount, true
		}
		return
	}
	is_good :: proc(search: ^Search, node: ^Ast_Node) -> bool {
		count := len(search.ranges)
		defer resize(&search.ranges, count)
		array, limit := search.pred.params[search.array], search.pred.params[search.limit]
		if (node.type == .Var || node.type == .Set) && (node.text == array || node.text == limit) do return false
		if node.type == .Forall || node.type == .Exists do for variable in variables_of(node) {
			for i := len(search.ranges) - 1; i >= 0; i -= 1 do if search.ranges[i].text == variable.text do return false
			if variable.type_name.name == IN_RANGE do append(&search.ranges, variable)
		}
		if node.type == .Index && is_name(first(node), array) {
			offset := offset_of(search, last(node)) or_return
			return (offset <= -1 if search.is_before else offset >= 0) && is_good(search, last(node))
		}
		if is_call(node) && len(node.meanings) == 1 {
			used := node.meanings[0]
			for argument, i in node.children {
				if !is_name(argument, array) {
					is_good(search, argument) or_return
					continue
				}
				frames := used.frames[:]
				if used == search.pred do frames = {search.frame}
				fits := false
				for frame in frames do if frame.array == i && frame.is_before == search.is_before {
					offset, is_known := offset_of(search, argument_of(node, used, frame.limit))
					if !is_known || offset > 0 && search.is_before || offset < 0 && !search.is_before do continue
					goes_by_limit := used.decreases != nil && is_name(used.decreases.children[0], used.params[frame.limit])
					fits ||= used != search.pred || offset == 0 || goes_by_limit && search.is_before || offset == 1 && !search.is_before
				}
				if !fits do return false
			}
			return true
		}
		if is_name(node, array) do return false
		if is_call_of_len(node) do return true
		for child in node.children do is_good(search, child) or_return
		return true
	}
	search := Search{pred = pred, frame = frame}
	return is_good(&search, body)
}

// No list has more nodes than fit in memory. So for the pointers in the code a pred like size(), which is at most 1 more than for the next
// node, never overflows. For what is only in a clause that would be wrong, and for a tree too: two nodes can have the same one below them.
limit_sizes :: proc() {
	is_at_most_depth :: proc(pred: ^Pred) -> bool {
		x := Value{type = pred.param_types[pred.shrinking], ast = pred.parameters[pred.shrinking]}
		depth := fresh_constant("depth", int_sort)
		smaller := at_most(int_const(0), depth)
		for term in subterms(pred.formula) do if is_app_of(term, pred.closed_declaration) do smaller = and(smaller, or(is_nil(x), less(term, depth)))
		return quick_check(and(smaller, less(depth, pred.formula)), nil, 50) == .L_FALSE
	}
	if len(verifier.real_pointers) == 0 || verifier.is_small do return
	for pred in slice.clone(verifier.preds[:]) do if pred.is_natural && pred.formula != nil && len(pred.group) == 1 && pred.decreases == nil && pred.result_type.kind == .Int {
		Pointer :: struct { using value: Value, condition: Term }
		about: [dynamic]Pointer
		for pointer in verifier.real_pointers do if pointer.type == pred.param_types[pred.shrinking] {
			append(&about, Pointer{pointer, true_formula})
			for field in fields_of(pointer) do if field.type == pointer.type do append(&about, Pointer{field, not(is_nil(pointer))})
		}
		if len(about) == 0 || !is_at_most_depth(pred) do continue
		for pointer in about do for declaration in versions_of(pred) {
			args := unknowns(pred.param_types)
			args[pred.shrinking] = pointer.ast
			size := apply(declaration, ..args)
			limit := implies(pointer.condition, at_most(size, big_number(MOST_ELEMENTS)))
			others := slice.clone_to_dynamic(args)
			ordered_remove(&others, pred.shrinking)
			append(&verifier.marks, limit if len(others) == 0 else for_all(others[:], {pattern(size)}, limit))
		}
	}
}

// What a pred adds for one element is what it is for i + 1 without what it is for i, and an induction shows if this is right: 0 <= i && i <
// n ==> sum(a[i := x], n) == sum(a, n) + x - a[i]
find_what_a_change_does :: proc(pred: ^Pred, parameters: []Term, formula: Term) {
	of :: proc(formula: Term, array, limit, new_array, new_limit: Term) -> Term {
		from, to := [2]Term{array, limit}, [2]Term{new_array, new_limit}
		return z3.substitute(z3_context, formula, 2, raw_data(&from), raw_data(&to))
	}
	call :: proc(pred: ^Pred, frame: Frame, declaration: ^z3.Func_Decl, parameters: []Term, array, limit: Term) -> Term {
		args := slice.clone(parameters)
		args[frame.array], args[frame.limit] = array, limit
		return apply(declaration, ..args)
	}
	for frame in pred.frames do if frame.is_before {
		a, n := parameters[frame.array], parameters[frame.limit]
		i, x := fresh_constant("at", int_sort), fresh_constant("element", sort_of(pred.param_types[frame.array].element))
		changed := with_element(a, i, x)
		one := int_const(1)
		limits := and(and(at_most(int_const(0), i), less(i, n)), at_most(n, big_number(limits_of(type_int).high)))
		added := sub(of(formula, a, n, changed, add(i, one)), call(pred, frame, pred.closed_declaration, parameters, changed, i))
		before := sub(of(formula, a, n, a, add(i, one)), call(pred, frame, pred.closed_declaration, parameters, a, i))
		difference := simplified(sub(added, before))
		parts: [dynamic]Term
		is_it := fresh_constant("is_it", int_sort)
		flatten(simplified(with_fewer_cases(and(limits, equal(is_it, difference)), true)), false, &parts)
		difference = nil
		for part in parts do if is_operation(part, z3.OP_EQ) && slice.contains(subterms(part), is_it) {
			difference = argument(part, 1) if argument(part, 0) == is_it else argument(part, 0)
		}
		if difference == nil || has_case(difference) && pred.param_types[frame.array].element.kind != .Bool do continue
		is_right := proc(changed, before, difference: Term) -> Term { return equal(changed, add(before, difference)) }
		less_by_one := sub(n, one)
		hypothesis := and(
			implies(less(i, less_by_one), is_right(call(pred, frame, pred.closed_declaration, parameters, changed, less_by_one), call(pred, frame, pred.closed_declaration, parameters, a, less_by_one), difference)),
			equal(call(pred, frame, pred.closed_declaration, parameters, changed, i), call(pred, frame, pred.closed_declaration, parameters, a, i)),
		)
		wrong := and(and(limits, hypothesis), not(is_right(of(formula, a, n, changed, n), formula, difference)))
		next := add(i, one)
		if quick_check(replaced(wrong, {n}, {next}), nil, 50) != .L_FALSE do continue
		if quick_check(and(less(i, less_by_one), wrong), nil, 50) != .L_FALSE do continue
		variables := slice.concatenate([][]Term{parameters, {i, x}})
		for declaration in versions_of(pred) {
			after := call(pred, frame, declaration, parameters, changed, n)
			append(&verifier.definitions_of_preds, for_all(variables, {pattern(after)}, implies(limits, is_right(after, call(pred, frame, declaration, parameters, a, n), difference))))
		}
	}
}
