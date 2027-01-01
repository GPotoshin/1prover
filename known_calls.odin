package main

import "core:fmt"
import "core:slice"
import "core:strings"
import "z3"

/*
PLUS in value(PLUS, {x, y}) is written out, so what value() says about it can be calculated before anything is tried:

	value(PLUS, {x, y}) == (y if x == 0 else value(PLUS, {x - 1, y}) + 1)

Whatever is used there about a part of PLUS is calculated too, and that comes to an end, because the parts get smaller. In value(PLUS, {x - 1, y})
only the numbers do, so it stays. The preds that don't lead back to value() can look at anything that is written out, like {x, y}[1]. Every call with
new ones in it is an equation of its own, so that the lemmas find it.
*/

Known_Calls :: struct {
	preds, by_numbers: map[^z3.Func_Decl]^Pred, // the ones that take something apart, and the others
	results: map[Term]Term, // what is written instead of a call
	bodies: map[Term]Term, // what it is equal to
	said: map[Term][]Said_By_Lemma, // or what it is equal to because of a lemma
	equations: Term,
	steps: int,
}

Said_By_Lemma :: struct {
	lemma: string,
	condition, result: Term,
}

has_programs :: proc() -> bool {
	for pred in verifier.preds do if pred.recursive && !pred.is_opaque && pred.opened.body != nil && is_inductive(pred.param_types[pred.shrinking]) && is_calculated(pred) do return true
	return false
}

with_calculated_calls :: proc(formula: Term) -> Term {
	ROUNDS :: 2
	if !has_programs() do return formula
	s := Known_Calls{equations = true_formula}
	for pred in verifier.preds do if pred.recursive && !pred.is_opaque && pred.opened.body != nil {
		for declaration in versions_of(pred) do if is_inductive(pred.param_types[pred.shrinking]) do s.preds[declaration] = pred; else do s.by_numbers[declaration] = pred
	}
	if uses_rules && !verifier.looked_for_rules do find_rules(&s)
	formula := with_calculated(&s, formula)
	// And with what the lemmas say about the calls that are in there. That can be about new ones, so it is done more than once.
	first := 0
	if uses_rules do for _ in 0..<ROUNDS {
		for lemma in verifier.lemma_theorems do if !verifier.is_rule[lemma] && may_find(verifier.theorem, lemma) do find_matches({}, lemma.lemma, lemma.key, and(formula, s.equations))
		count := len(automatic_lemmas)
		for i in first..<count do automatic_lemmas[i].formula = with_calculated(&s, automatic_lemmas[i].formula)
		first = count
	}
	if uses_rules do add_simple_forms(&s, formula)
	return and(formula, s.equations)
}

with_calculated :: proc(s: ^Known_Calls, formula: Term) -> Term {
	formula := with_known_numbers(s, formula)
	swaps: Swaps
	for term in subterms(formula) do if is_application(term) {
		pred := s.preds[function_of(term)]
		if pred == nil || !is_calculated(pred) {
			if other := s.by_numbers[function_of(term)]; other != nil && function_of(term) == other.open_declaration do open_by_number(s, term)
			continue
		}
		args := arguments(term)
		for &arg in args do arg = simplified(arg) // as they are in what comes out
		result, call := calculate_call(s, pred, args), apply(pred.closed_declaration, ..args)
		body := s.bodies[call]
		is_closed := function_of(term) == pred.closed_declaration
		says, is_said := s.said[call]
		if is_said && !is_closed do for one in says do for part in subterms(one.result) do if is_application(part) && function_of(part) in s.by_numbers do open_by_number(s, part)
		if body == nil || is_closed && has_calls(s, result) { // that one is from a hypothesis, which is used and not opened
			if !is_said do continue
			body = call
		}
		swap(&swaps, term, body)
		add_results(s, call)
		if closed := apply(pred.closed_declaration, ..arguments(term)); closed != body do s.equations = and(s.equations, equal(closed, body)) // for a lemma about the whole
		add_results(s, body)
	}
	return swapped(formula, swaps)
}

// For all calls in it, and the ones in these. What a lemma says only counts for a call that is really used.
add_results :: proc(s: ^Known_Calls, a: Term) {
	for part in subterms(a) {
		if says, is_said := s.said[part]; is_said && !verifier.used_rules[part] {
			verifier.used_rules[part] = true
			for one in says {
				append(&automatic_lemmas, Automatic_Lemma{name = one.lemma, formula = implies(one.condition, equal(part, one.result)), mark = fresh_constant("lemma", bool_sort)})
				add_results(s, one.condition)
				add_results(s, one.result)
			}
		}
		if body := s.bodies[part]; body != nil {
			delete_key(&s.bodies, part)
			s.equations = and(s.equations, equal(part, body))
			add_results(s, body)
		}
	}
}

/*
A lemma like value(TIMES, {x, y}) == x * y says what comes out of a call, so nobody has to look into TIMES for that. A large program stays small that
way: whatever has a lemma is used and not opened, unless the lemma requires something that may not be true there.
*/
Known_Result :: struct {
	lemma: string,
	call, condition, result: Term,
	unknowns: []Term,
}

uses_rules: bool

find_rules :: proc(s: ^Known_Calls) {
	add_rules :: proc(s: ^Known_Calls, lemma: string, says, condition: Term, unknowns: []Term) {
		before, after, is_implication := implication(says)
		switch {
		case is_implication: add_rules(s, lemma, after, and(condition, before), unknowns)
		case is_operation(says, z3.OP_AND): for part in arguments(says) do add_rules(s, lemma, part, condition, unknowns)
		case is_operation(says, z3.OP_NOT): add_rule(s, lemma, argument(says, 0), condition, false_formula, unknowns)
		case is_operation(says, z3.OP_EQ): for at in 0..<2 do add_rule(s, lemma, argument(says, at), condition, argument(says, 1 - at), unknowns)
		case: add_rule(s, lemma, says, condition, true_formula, unknowns)
		}
	}
	add_rule :: proc(s: ^Known_Calls, lemma: string, call, condition, result: Term, unknowns: []Term) {
		call := simplified(call)
		pred := s.preds[function_of(call)] if is_application(call) else nil
		if pred == nil || !is_calculated(pred) || !is_written_out(argument(call, pred.shrinking)) do return
		for unknown in unknowns do if !contains(call, unknown) do return
		append(&verifier.rules, Known_Result{lemma, call, condition, result, unknowns})
	}
	verifier.looked_for_rules = true
	for lemma in verifier.lemma_theorems do if may_find(verifier.theorem, lemma) do if says, unknowns, _, ok := with_unknowns(lemma.lemma); ok {
		before := len(verifier.rules)
		add_rules(s, lemma.key, with_closed_calls(says), true_formula, unknowns)
		verifier.is_rule[lemma] = len(verifier.rules) > before
	}
}

// The result is calculated like a definition: whatever is in it about a part of the program. Returns true if that is all there is to know.
follow_rules :: proc(s: ^Known_Calls, pred: ^Pred, call: Term) -> bool {
	found: [dynamic]Said_By_Lemma
	is_always_true := false
	for rule in verifier.rules do if function_of(rule.call) == function_of(call) {
		values := values_that_fit(s, rule, with_closed_calls(call))
		if values == nil do continue
		seen := terms_in(arguments(call))
		says := [2]Term{rule.condition, rule.result}
		for &part in says do part = simplified(calculated(s, simplified(replaced(part, rule.unknowns, values)), pred, argument(call, pred.shrinking), &seen))
		append(&found, Said_By_Lemma{rule.lemma, says[0], says[1]})
		is_always_true ||= only_needs_naturals(s, says[0])
	}
	if len(found) > 0 do s.said[call] = found[:]
	return is_always_true
}

only_needs_naturals :: proc(s: ^Known_Calls, condition: Term) -> bool {
	for part in conjuncts(condition) do if part != true_formula {
		is_limit := is_operation(part, z3.OP_GE) && argument(part, 1) == int_const(0) && is_natural(s, argument(part, 0)) || is_operation(part, z3.OP_LE) && argument(part, 0) == int_const(0) && is_natural(s, argument(part, 1))
		if !is_limit do return false
	}
	return true
}

// Which values make it the call of the rule? What isn't written out, like len(y), can only be compared once all of them are known.
values_that_fit :: proc(s: ^Known_Calls, rule: Known_Result, call: Term) -> []Term {
	Search :: struct {
		unknowns, values: []Term,
		later: [dynamic][2]Term,
	}
	fits :: proc(search: ^Search, pattern, term: Term) -> bool {
		if pattern == term do return true
		at, is_unknown := slice.linear_search(search.unknowns, pattern)
		switch {
		case is_unknown && search.values[at] == nil: search.values[at] = term
		case is_app_of(pattern, verifier.code_of_nat):
			return fits(search, argument(pattern, 0), argument(term, 0) if is_app_of(term, verifier.code_of_nat) else apply(encodings.limits[type_stored_nat], term))
		case is_written_out(pattern):
			if !is_application(term) || function_of(term) != function_of(pattern) do return false
			for part, i in arguments(pattern) do if !fits(search, part, argument(term, i)) do return false
		case: append(&search.later, [2]Term{pattern, term})
		}
		return true
	}
	search := Search{unknowns = rule.unknowns, values = make([]Term, len(rule.unknowns))}
	for part, i in arguments(rule.call) do if !fits(&search, part, argument(call, i)) do return nil
	for pair in search.later do if slice.contains(search.values, nil) do is_same_with_values(pair[0], pair[1], rule.unknowns, search.values)
	if slice.contains(search.values, nil) do return nil
	for pair in search.later {
		seen: map[Term]Term
		pattern := simplified(replaced(pair[0], rule.unknowns, search.values))
		if pattern != pair[1] && simplified(calculated(s, pattern, nil, nil, &seen)) != simplified(calculated(s, simplified(pair[1]), nil, nil, &seen)) do return nil
	}
	return search.values
}

terms_in :: proc(terms: []Term) -> (seen: map[Term]Term) {
	for term in terms do for part in subterms(term) do seen[part] = part
	return
}

// fold(PLUS, n) gets smaller by its number, but what it says about PLUS once it is opened can be calculated too.
open_by_number :: proc(s: ^Known_Calls, term: Term) {
	pred := s.by_numbers[function_of(term)]
	args := arguments(term)
	for &arg in args do arg = simplified(arg)
	call := apply(pred.closed_declaration, ..args)
	if call in s.results do return
	for type, i in pred.param_types do if is_inductive(type) && is_written_out(args[i]) {
		s.results[call] = call
		seen := terms_in(args)
		body := simplified(calculated(s, simplified(replaced(pred.opened.body, pred.opened.args, args)), pred, nil, &seen))
		s.equations = and(s.equations, equal(call, body))
		add_results(s, body)
		return
	}
}

// If all numbers are known, like in rest_from(0, 3), then it is clear how often it uses itself.
with_known_numbers :: proc(s: ^Known_Calls, formula: Term) -> Term {
	swaps: Swaps
	for term in subterms(formula) do if known := by_known_numbers(s, term); known != nil do swap(&swaps, term, known)
	return swapped(formula, swaps)
}

by_known_numbers :: proc(s: ^Known_Calls, term: Term) -> (result: Term) {
	MOST :: 200
	pred := s.by_numbers[function_of(term)] if is_application(term) else nil
	if pred == nil || pred.decreases == nil || s.steps >= MOST do return nil
	for arg, i in arguments(term) do if mentions(pred.decreases, pred.params[i]) do if _, is_known := known_number(simplified(arg)); !is_known do return nil
	s.steps += 1
	result = simplified(replaced(pred.opened.body, pred.opened.args, arguments(term)))
	swaps: Swaps
	for part in subterms(result) do if is_application(part) && function_of(part) in s.by_numbers {
		known := by_known_numbers(s, part)
		if known == nil do return nil
		swap(&swaps, part, known)
	}
	return simplified(swapped(result, swaps))
}

has_calls :: proc(s: ^Known_Calls, a: Term, besides: map[Term]Term = nil) -> bool {
	for part in subterms(a) do if is_application(part) && function_of(part) in s.preds && part not_in besides do return true
	return false
}

// For the others facts_about_nodes() is enough.
is_calculated :: proc(pred: ^Pred) -> bool { return pred.can_stay || is_list(pred.param_types[pred.shrinking]) || is_union(pred.param_types[pred.shrinking]) }

is_written_out :: proc(a: Term) -> bool { return is_application(a) && function_kind(function_of(a)) == z3.OP_DT_CONSTRUCTOR }

calculate_call :: proc(s: ^Known_Calls, pred: ^Pred, args: []Term) -> (result: Term) {
	MOST :: 300
	call := apply(pred.closed_declaration, ..args)
	if known, is_known := s.results[call]; is_known do return known
	if !is_written_out(args[pred.shrinking]) || len(s.results) == MOST do return call
	s.results[call] = call
	if uses_rules && follow_rules(s, pred, call) do return call
	seen, given := terms_in(args), terms_in(args)
	body := simplified(calculated(s, simplified(replaced(pred.opened.body, pred.opened.args, args)), pred, args[pred.shrinking], &seen))
	s.bodies[call] = body
	is_a_call := is_application(body) && function_of(body) in s.preds
	if is_a_call || is_inductive(pred.result_type) || !has_calls(s, body, given) do s.results[call] = body
	return s.results[call]
}

// All that is in it about a part of 'whole', or with a pred that comes before this one. What was there already stays as it is.
calculated :: proc(s: ^Known_Calls, a: Term, by: ^Pred, whole: Term, seen: ^map[Term]Term) -> (result: Term) {
	if !is_application(a) || argument_count(a) == 0 do return a
	if known, is_known := seen[a]; is_known do return known
	defer seen[a] = result
	args := arguments(a)
	is_changed := false
	for &arg in args {
		before := arg
		arg = calculated(s, arg, by, whole, seen)
		is_changed ||= arg != before
	}
	result = simplified(z3.update_term(z3_context, a, u32(len(args)), raw_data(args))) if is_changed else a
	if !is_application(result) do return
	if pred := s.preds[function_of(result)]; pred != nil {
		about := argument(result, pred.shrinking)
		if by == nil || !slice.contains(by.group[:], pred) || about != whole && whole != nil && contains(whole, about) do return calculate_call(s, pred, arguments(result))
	}
	if known := by_known_numbers(s, result); known != nil do return calculated(s, known, by, whole, seen)
	if is_app_of(result, encodings.limits[type_stored_nat]) && is_app_of(argument(result, 0), verifier.code_of_nat) && is_natural(s, argument(argument(result, 0), 0)) do return argument(argument(result, 0), 0)
	return
}

is_natural :: proc(s: ^Known_Calls, a: Term) -> bool {
	if n, is_known := known_number(a); is_known do return n >= 0
	if is_app_of(a, encodings.limits[type_stored_nat]) do return true
	if always, is_known := verifier.intervals[a]; is_known && always.low >= 0 do return true
	if !is_application(a) do return false
	if pred := s.preds[function_of(a)]; pred != nil do return pred.is_natural && !pred.only_natural
	if !is_operation(a, z3.OP_ADD) && !is_operation(a, z3.OP_MUL) do return false
	for part in arguments(a) do if !is_natural(s, part) do return false
	return true
}

/*
What a lemma says about a call is used under a quantifier too:

	exists i :: value(SQUARE, {i}) == x      is      exists i :: i * i == x

It is calculated for an i that nothing is known about but its limits. Quantifiers with the same simple form are equal, and one that is like no other
is equal to its form.
*/
Simple_Form :: struct {
	quantifier, form: Term,
	lemmas: [dynamic]string,
}

add_simple_forms :: proc(s: ^Known_Calls, formula: Term) {
	parts := []Term{formula, s.equations}
	about := slice.concatenate([][]Term{parts, make([]Term, len(automatic_lemmas))})
	for lemma, i in automatic_lemmas do about[len(parts)+i] = lemma.formula
	forms: [dynamic]Simple_Form
	seen: map[Term]bool
	for one in about do for part in subterms(one) do if is_forall(part) && !seen[part] {
		seen[part] = true
		form := Simple_Form{quantifier = part}
		form.form = simple_form(s, part, &form.lemmas)
		append(&forms, form)
	}
	for one, i in forms {
		equal_to, lemmas := one.form, one.lemmas
		for other in forms[:i] do if other.form == one.form {
			equal_to = other.quantifier
			for name in other.lemmas do add_once(&lemmas, name)
			break
		}
		fact := equal(one.quantifier, equal_to)
		if len(lemmas) > 0 do append(&automatic_lemmas, Automatic_Lemma{name = strings.join(lemmas[:], "\n"), formula = fact, mark = fresh_constant("lemma", bool_sort)})
		else if equal_to != one.form do s.equations = and(s.equations, fact)
	}
}

simple_form :: proc(s: ^Known_Calls, quantifier: Term, lemmas: ^[dynamic]string, depth := 0) -> (form: Term) {
	form = quantifier
	for _ in 0..<3 { // what a lemma says can have closer limits in it
		if !is_forall(form) do return
		names := constants_for(form)
		parts: [dynamic]Term
		flatten(body_for(form, names), true, &parts) // everything that is true for one that breaks it
		// The same name always has the same lower limit, because what is known about a call with it is remembered.
		for &name, i in names {
			least := ANYTHING.low
			for part in parts do if low, high, distance, is_limit := comparison(part); is_limit && distance >= 0 && high == name do if n, is_known := known_number(low); is_known do least = max(least, i128(n) + distance)
			known := z3.mk_const(z3_context, symbol(fmt.tprintf("one%d.%d from %d", depth, i, least)), sort_in(name))
			if least != ANYTHING.low do verifier.intervals[known] = {least, ANYTHING.high}
			for &part in parts do part = replaced(part, {name}, {known})
			name = known
		}
		all := true_formula
		for part in parts do all = and(all, without_calls(s, part, lemmas, depth))
		before := form
		if len(names) == 1 && sort_in(names[0]) == int_sort {
			conditions := conjuncts(simplified(all))
			if divisor, says, is_solved := with_quotient(conditions[:], names[0]); is_solved && least_of(divisor) > 0 do return simplified(not(says))
		}
		form = simplified(z3.mk_forall_const(z3_context, 0, u32(len(names)), raw_data(names), 0, nil, simplified(not(all))))
		if form == before do return
	}
	return
}

least_of :: proc(a: Term) -> i128 {
	if n, is_known := known_number(a); is_known do return i128(n)
	return (verifier.intervals[a] or_else ANYTHING).low
}

without_calls :: proc(s: ^Known_Calls, a: Term, lemmas: ^[dynamic]string, depth: int, step := 0) -> Term {
	MOST_STEPS :: 30
	if is_forall(a) do return simple_form(s, a, lemmas, depth + 1)
	if !is_application(a) || argument_count(a) == 0 || step == MOST_STEPS do return a
	args := arguments(a)
	for &arg in args do arg = without_calls(s, arg, lemmas, depth, step)
	result := simplified(z3.update_term(z3_context, a, u32(len(args)), raw_data(args)))
	pred := s.preds[function_of(result)] if is_application(result) else nil
	if pred == nil do return result
	args = arguments(result)
	after, call := calculate_call(s, pred, args), apply(pred.closed_declaration, ..args)
	for one in s.said[call] do if only_needs_naturals(s, one.condition) {
		add_once(lemmas, one.lemma)
		return without_calls(s, one.result, lemmas, depth, step + 1)
	}
	return call if after == call else without_calls(s, after, lemmas, depth, step + 1)
}
