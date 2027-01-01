package main

import "core:slice"
import "core:time"
import "z3"

/*
Z3 has a hard time with x * y. But most proofs with products are linear as soon as the right inequalities are multiplied:

	0 <= i, d <= eps * x                 it follows that i * d <= eps * (i * x)

So this multiplies them, and each product like i * x is only another variable then. A factor is anything that is in a product already:

	- two bounds that are only about factors
	- the sign of a factor, like 0 <= i or 1 <= i, with any bound, and two such signs with any bound
	- an equation like sum(a, i + 1) = sum(a, i) + a[i] with what sum(a, i + 1) is multiplied with

All of these are true whatever the formula says. Z3 is slow with exact fractions like 1/2^106, so it matters more how many facts there
are than how hard they are.
*/

Bound :: struct {
	polynomial: Term, // is >= 0, or = 0 for an equation
	condition: Term,
	atoms: []Term, // what is alone in a summand, x in 2 * x + y * z
	factors: []Term,
	is_equation, is_strict, is_sign: bool,
}

Products :: struct {
	bounds: [dynamic]Bound,
	known: map[Term]int,
	factors: map[Term]bool,
	monomials, found: [dynamic]Term,
	seen, is_found, used_once, from_one: map[Term]bool,
	settings: ^z3.Params,
}

MOST_PRODUCTS :: 1200

// 'som' makes a sum of products out of everything.
settings_for_products :: proc() -> ^z3.Params { return make_settings({"som", true}, {"sort_sums", !verifier.has_reals}) }

NO_PRODUCTS := []Setting{{"smt.arith.nl", false}, {"smt.arith.solver", u32(2)}}

// The formula in another form, and the products. Everything together is true exactly if the formula is.
with_products :: proc(formula: Term, is_all_closed := false) -> []Term {
	p := Products{settings = settings_for_products()}
	all := prepared_for_products(formula)
	if verifier.has_reals do return products_of(&p, all, is_all_closed)
	either_one := false_formula
	for one in cases_of(all) do if one != false_formula {
		p := Products{settings = p.settings}
		parts := products_of(&p, one, is_all_closed)
		if !slice.contains(parts, false_formula) do either_one = or(either_one, all_of(parts))
	}
	return slice.clone([]Term{either_one})
}

prepared_for_products :: proc(formula: Term) -> Term {
	has_facts := !verifier.has_reals
	all := with_elements_of_parts(with_stored_elements(in_order(with_fewer_cases(revealed(formula), has_facts))))
	if has_facts do all = with_quotients(all)
	instances, comparisons := instances_of_definitions(all)
	if verifier.has_reals do instances, comparisons = and(instances, comparisons), true_formula
	all = with_elements_of_parts(with_fewer_cases(revealed(and(all, instances)), has_facts))
	if comparisons != true_formula {
		before := conjuncts(all)
		for part in conjuncts(in_order(with_fewer_cases(revealed(and(all, comparisons)), true))) do if !is_operation(part, z3.OP_OR) && !slice.contains(before[:], part) do all = and(all, part)
	}
	if wants_lemmas.is_wanted do find_lemmas_about_calls(all)
	if len(automatic_lemmas) > 0 do all = with_instances_of_lemmas(all)
	has_new_calls := false
	for lemma in automatic_lemmas do has_new_calls ||= lemma.triggered != nil
	if has_new_calls {
		facts, _ := instances_of_definitions(all, only_facts = true)
		all = and(all, facts)
	}
	return all if verifier.has_reals else in_order(with_fewer_cases(with_elements_of_parts(all), true))
}

// With e = 2 * half + rest what is known about q * e is about q * half too.
with_quotients :: proc(formula: Term) -> Term {
	MOST :: 1 << 20 // not what comes from an overflow
	swaps: Swaps
	facts := true_formula
	for part in subterms(formula) do if (is_operation(part, z3.OP_IDIV) || is_operation(part, z3.OP_MOD)) && !is_open(part) {
		divisor := known_number(argument(part, 1)) or_continue
		if divisor < 2 || divisor > MOST || slice.contains(swaps.from[:], part) do continue
		x := argument(part, 0)
		quotient, rest := fresh_constant("quotient", int_sort), fresh_constant("rest", int_sort)
		swap(&swaps, z3.mk_div(z3_context, x, int_const(divisor)), quotient)
		swap(&swaps, z3.mk_mod(z3_context, x, int_const(divisor)), rest)
		facts = and(facts, and(equal(x, add(multiply(int_const(divisor), quotient), rest)), is_between(rest, {0, i128(divisor) - 1})))
	}
	return and(swapped(formula, swaps), swapped(facts, swaps)) if facts != true_formula else formula
}

/*
There is at most one q with q * d == x, so nobody has to look for it:

	exists q :: q * d == x && p(q)      is      x % d == 0 && p(x / d)      if d isn't 0
*/
with_found_quotients :: proc(formula: Term) -> Term {
	if !contains_quantifier(formula) do return formula
	facts := true_formula
	for part in subterms(formula) do if is_about_numbers(part) && count_of(part) == 1 {
		q := constants_for(part)[0]
		conditions: [dynamic]Term
		flatten(body_for(part, {q}), true, &conditions)
		if divisor, says, ok := with_quotient(conditions[:], q); ok do facts = and(facts, or(equal(divisor, int_const(0)), equal(part, not(says))))
	}
	return and(formula, facts)
}

// What the conditions are for the only q that they can be true for
with_quotient :: proc(conditions: []Term, q: Term) -> (divisor, says: Term, ok: bool) {
	for one, i in conditions do if is_operation(one, z3.OP_EQ) do sides: for at in 0..<2 {
		product, x := argument(one, at), argument(one, 1 - at)
		if !is_operation(product, z3.OP_MUL) || contains(x, q) do continue
		divisor = nil
		is_there := false
		for factor in arguments(product) do if factor == q && !is_there do is_there = true
		else if contains(factor, q) do continue sides
		else do divisor = multiply(divisor, factor) if divisor != nil else factor
		if !is_there || divisor == nil do continue
		says = equal(z3.mk_mod(z3_context, x, divisor), int_const(0))
		for other, j in conditions do if j != i do says = and(says, replaced(other, {q}, {z3.mk_div(z3_context, x, divisor)}))
		return divisor, says, true
	}
	return
}

with_known_constants :: proc(formula: Term) -> Term {
	MOST_SUMMANDS :: 4
	is_constant :: proc(ast: Term) -> bool {
		return is_application(ast) && argument_count(ast) == 0 && function_kind(function_of(ast)) == z3.OP_UNINTERPRETED
	}
	formula := formula
	search: for {
		parts := conjuncts(formula)
		equations: for part in parts do if is_operation(part, z3.OP_EQ) && sort_in(argument(part, 0)) == int_sort {
			difference := in_order(sub(argument(part, 0), argument(part, 1)))
			summands := summands_of(difference)
			if len(summands) > MOST_SUMMANDS do continue
			known: Term
			sign := 0
			for summand in summands {
				if is_number(summand) do continue
				is_negated := is_operation(summand, z3.OP_MUL) && argument_count(summand) == 2 && is_number(argument(summand, 0))
				name := argument(summand, 1) if is_negated else summand
				if !is_constant(name) do continue equations
				if known != nil do continue
				if !is_negated do known, sign = name, 1
				else if argument(summand, 0) == int_const(-1) do known, sign = name, -1
			}
			if known == nil do continue
			value := in_order(sub(known, difference) if sign == 1 else add(known, difference))
			formula = in_order(with_fewer_cases(in_order(replaced(formula, {known}, {value})), true))
			continue search
		}
		return formula
	}
}

// What a part of a slice is, without a forall: a[low:][i] is a[low + i], a[i:][j:] is a[i + j:], and an element that was changed in a is
// changed in a[low:] too.
with_elements_of_parts :: proc(formula: Term) -> Term {
	simpler :: proc(term: Term) -> Term {
		if is_operation(term, z3.OP_SELECT) && argument_count(term) == 2 && is_part(argument(term, 0)) {
			part := argument(term, 0)
			return element_at(argument(part, 0), add(argument(part, 1), argument(term, 1)))
		}
		if !is_part(term) do return nil
		whole, low := argument(term, 0), argument(term, 1)
		switch {
		case low == int_const(0): return whole
		case is_part(whole): return apply(function_of(term), argument(whole, 0), add(argument(whole, 1), low))
		case is_operation(whole, z3.OP_STORE) && argument_count(whole) == 3:
			return z3.mk_store(z3_context, apply(function_of(term), argument(whole, 0), low), sub(argument(whole, 1), low), argument(whole, 2))
		}
		return nil
	}
	formula := in_order(formula)
	if len(verifier.parts) > 0 do search: for {
		for term in subterms(formula) do if !is_open(term) do if other := simpler(term); other != nil {
			term, other := term, other
			formula = in_order(replaced(formula, {term}, {other}))
			continue search
		}
		break
	}
	return formula
}

// Is the formula impossible? If the products aren't enough then it is split, until there is a case that is possible or that can't be split
// anymore.
impossible_by_cases :: proc(formula: Term, milliseconds: u32) -> z3.LBool {
	MOST_SPLITS :: 5
	MILLISECONDS_FOR_A_CASE :: 100
	Search :: struct {
		settings: ^z3.Params,
		start: time.Duration,
		milliseconds: u32,
	}
	is_closed :: proc(search: ^Search, formula: Term, splits_left: int) -> z3.LBool {
		if formula == false_formula do return .L_FALSE
		spent := u32((time_of_processor() - search.start) / time.Millisecond)
		if search.milliseconds > 0 && spent >= search.milliseconds {
			is_out_of_time = true
			return .L_UNDEF
		}
		p := Products{settings = search.settings}
		parts := products_of(&p, formula, false)
		if slice.contains(parts, false_formula) do return .L_FALSE
		solver := quick_solver(max(u32), ..NO_PRODUCTS)
		for part in parts do z3.solver_assert(z3_context, solver, part)
		closed := check_in_time(solver, min(MILLISECONDS_FOR_A_CASE, search.milliseconds - spent) if search.milliseconds > 0 else MILLISECONDS_FOR_A_CASE, patience = 1000) == .L_FALSE
		is_out_of_time = false // only this case was
		if closed do return .L_FALSE
		if splits_left == 0 do return .L_UNDEF
		condition := condition_to_split(formula)
		if condition == nil do return .L_UNDEF
		for one in ([2]Term{condition, not(condition)}) {
			if result := is_closed(search, with_known_constants(in_order(with_fewer_cases(and(formula, one), true))), splits_left - 1); result != .L_FALSE do return result
		}
		return .L_FALSE
	}
	search := Search{start = time_of_processor(), milliseconds = milliseconds, settings = settings_for_products()}
	question := with_known_constants(prepared_for_products(formula))
	if is_proved_already({question}) do return .L_FALSE
	if is_answered_already({question}) do return .L_UNDEF
	result := is_closed(&search, question, MOST_SPLITS)
	if result == .L_FALSE do note_proof({question})
	return result
}

cases_of :: proc(formula: Term) -> []Term {
	MOST_SPLITS :: 2
	cases: [dynamic]Term
	append(&cases, formula)
	for _ in 0..<MOST_SPLITS {
		longer: [dynamic]Term
		for one in cases {
			if condition := condition_to_split(one); condition == nil do append(&longer, one)
			else do for one_way in ([2]Term{condition, not(condition)}) do append(&longer, in_order(with_fewer_cases(and(one, one_way), true)))
		}
		cases = longer
	}
	return cases[:]
}

condition_to_split :: proc(formula: Term) -> (best: Term) {
	count, size: map[Term]int
	for part in subterms(formula) do if is_operation(part, z3.OP_ITE) && !is_open(part) {
		condition := argument(part, 0)
		for is_operation(condition, z3.OP_NOT) do condition = argument(condition, 0)
		if low, _, _, is_comparison := comparison(condition); !is_comparison || low == nil || has_case(condition) do continue
		count[condition] += 1
		size[condition] = len(subterms(condition))
		if best == nil || size[condition] < size[best] || size[condition] == size[best] && count[condition] > count[best] do best = condition
	}
	return
}

products_of :: proc(p: ^Products, formula: Term, is_all_closed: bool) -> []Term {
	all := with_elements_that_fit(formula)
	if !is_all_closed do all = with_known_calls(p, all)
	all = with_multiples(in_order(all))
	all = normal(p, without_cases(all))
	all = normal(p, with_whole_products(all))
	solved: [dynamic]Term
	if !verifier.has_reals do all = with_solved_equations(p, all, &solved)
	find_monomials(p, all)
	if verifier.has_reals do all = with_counts_from_one(p, all)
	parts := conjuncts(all)
	for part in parts do find_bounds(p, part, nil, true)
	// Inspect existing absolute values without declaring a real function.
	// Registering one here switches later integer checks to real arithmetic.
	both_ways := sizes_from_above(p) if verifier.has_reals else nil
	alone, together, lines := facts_of_reals_in(all, only_ground = true, has_more = false)
	to_multiply := 0
	main := main_factors(p)
	for facts, i in ([][]Term{alone, together, lines}) {
		for fact in facts {
			for part in conjuncts(normal(p, fact)) do if is_useful(part, main) && !is_needless_choice(part, both_ways) do append(&parts, part)
		}
		if i == 0 do to_multiply = len(parts)
	}
	for part in parts do find_monomials(p, part)
	for part in parts[:to_multiply] do find_bounds(p, part, nil, true)
	for &bound in p.bounds do describe(p, &bound)
	leave_out_known_bounds(p)
	multiply_bounds(p, main)
	append(&parts, ..p.found[:])
	append(&parts, ..solved[:])
	name_products(parts[:])
	return parts[:]
}

find_lemmas_about_calls :: proc(formula: Term) {
	found: [dynamic]Term
	for term in subterms(formula) do if is_call_of_pred(term) do for part in arguments(term) do add_once(&found, part)
	be_quiet()
	verifier.has_all_patterns = true
	defer verifier.has_all_patterns = false
	if len(found) == 0 && len(verifier.inductions) == 0 do return
	find_instances(wants_lemmas.check, found[:], formula)
}

with_instances_of_lemmas :: proc(formula: Term) -> Term {
	add_calls :: proc(calls: ^map[Term]bool, formula: Term) {
		for term in subterms(in_order(with_closed_calls(formula))) do if is_call_of_pred(term) do calls[term] = true
	}
	known: map[Term]bool
	add_calls(&known, formula)
	for lemma in automatic_lemmas do if lemma.triggered != nil do add_calls(&known, with_elements_of_parts(revealed(lemma.triggered)))
	types := elements_that_fit(formula)
	instances: [dynamic]Term
	is_there: map[Term]bool
	for part in conjuncts(formula) do is_there[part] = true
	for lemma in automatic_lemmas {
		formula := in_order(revealed(lemma.formula))
		for part in subterms(formula) do if elements, ok := verifier.says_elements_fit[part]; ok && types[elements.array] == elements.type {
			formula = replaced(formula, {part}, {true_formula})
		}
		append(&instances, with_elements_of_parts(formula))
	}
	all := formula
	search: for part in conjuncts(in_order(with_fewer_cases(and(formula, all_of(instances[:])), true))) do if !is_there[part] {
		calls: map[Term]bool
		add_calls(&calls, part)
		for call in calls do if !known[call] do continue search
		if len(calls) > 0 do all = and(all, part)
	}
	return all
}

elements_that_fit :: proc(formula: Term) -> (types: map[Term]^Type) {
	for part in conjuncts(formula) do if elements, ok := verifier.says_elements_fit[part]; ok do types[elements.array] = elements.type
	return
}

// In a pred it isn't known that an element of a slice fits in its type, so there it is int!(a[i]), see as_int(). Here that is known.
with_elements_that_fit :: proc(formula: Term) -> Term {
	types := elements_that_fit(formula)
	swaps: Swaps
	all := formula
	for term in subterms(formula) do if is_application(term) && !is_open(term) {
		if is_operation(term, z3.OP_SELECT) && argument_count(term) == 2 {
			if type := types[argument(term, 0)]; type != nil do all = and(all, fits_type(type, term))
		} else if argument_count(term) == 1 do for limited in verifier.limited_types do if function_of(term) == encodings.limits[limited.type] {
			element := argument(term, 0)
			if is_operation(element, z3.OP_SELECT) && types[argument(element, 0)] == limited.type || is_app_of(element, encodings.limits[limited.type]) do swap(&swaps, term, element)
			else do all = and(all, fits_type(limited.type, term))
		}
	}
	return swapped(all, swaps)
}

with_stored_elements :: proc(formula: Term) -> Term {
	formula := formula
	for part in conjuncts(formula) do if is_operation(part, z3.OP_EQ) do for i in 0..<2 {
		array, stored := argument(part, i), argument(part, 1 - i)
		if !is_application(array) || argument_count(array) > 0 || !(is_operation(stored, z3.OP_STORE) || is_part(stored)) || is_open(stored) do continue
		if slice.contains(subterms(stored), array) do continue
		formula = replaced(formula, {array}, {stored})
		break
	}
	return formula
}

// An equation like value(a, i + 1) = value(a, i) + a[i] * power(i) says what one of its terms is, and that takes its place everywhere. What
// only follows from equations is 0 = 0 then.
with_solved_equations :: proc(p: ^Products, formula: Term, solved: ^[dynamic]Term) -> Term {
	all := conjuncts(formula)
	for &part in all do if is_operation(part, z3.OP_EQ) && sort_in(argument(part, 0)) == int_sort && !is_open(part) && !has_case(part) {
		part = equal(int_to_real(argument(part, 0)), int_to_real(argument(part, 1)))
	}
	formula := normal(p, all_of(all[:]))
	search: for {
		parts := conjuncts(formula)
		in_products: map[Term]bool
		for part in subterms(formula) do if is_operation(part, z3.OP_MUL) do if factors := factors_of(part); len(factors) > 1 do for factor in factors do in_products[factor] = true
		for part, i in parts do if is_operation(part, z3.OP_EQ) && is_arithmetic(argument(part, 0)) && !is_open(part) {
			x, y := argument(part, 0), argument(part, 1)
			if sort_in(x) == int_sort do x, y = int_to_real(x), int_to_real(y)
			polynomial := normal(p, sub(x, y))
			term, value := term_of_equation(p, polynomial, in_products)
			if term == nil do continue
			append(solved, equal(term, value))
			ordered_remove(&parts, i)
			if !is_call_of_pred(argument(term, 0)) do for &other in parts do if as_real := real_comparison(other); as_real != nil && slice.contains(subterms(other), argument(term, 0)) do other = as_real
			rest := all_of(parts[:])
			formula = normal(p, replaced(rest, {term}, {value}))
			continue search
		}
		return formula
	}
}

is_call_of_pred :: proc(term: Term) -> bool {
	for pred in verifier.preds do if pred.recursive && is_application(term) && (function_of(term) == pred.open_declaration || function_of(term) == pred.closed_declaration) do return true
	return false
}

known_comparison :: proc(part: Term) -> (low, high: Term, distance: i128, ok: bool) {
	if !is_operation(part, z3.OP_NOT) do return comparison(part)
	high, low, distance = comparison(argument(part, 0)) or_return
	return low, high, 1 - distance, distance >= 0
}

real_comparison :: proc(part: Term) -> Term {
	low, high, distance, ok := known_comparison(part)
	if !ok || distance < 0 || is_open(part) || has_case(part) do return nil
	return real_at_most(int_to_real(add(low, int_const(i64(distance)))), int_to_real(high))
}

term_of_equation :: proc(p: ^Products, polynomial: Term, in_products: map[Term]bool) -> (term, value: Term) {
	summands := summands_of(polynomial)
	best := 0
	for summand, i in summands {
		factors := factors_of(summand)
		if len(factors) != 1 || !is_operation(factors[0], z3.OP_TO_REAL) do continue
		inside := argument(factors[0], 0)
		if !is_application(inside) || is_number(inside) || is_operation(inside, z3.OP_ITE) do continue
		points := 2 if is_call_of_pred(inside) else 1 if in_products[factors[0]] else 0
		if points <= best do continue
		is_twice := false
		for other, j in summands do if i != j do for part in subterms(other) do is_twice ||= part == inside
		if is_twice do continue
		best, term = points, factors[0]
		number := argument(summand, 0) if is_operation(summand, z3.OP_MUL) else real_one()
		rest := normal(p, sub(polynomial, summand))
		value = normal(p, multiply(rest, in_order(z3.mk_div(z3_context, real_number("-1"), number))))
	}
	return
}

// If power(n + 1) = 10 * power(n) is known then x * power(n + 1) is 10 * x * power(n), and that isn't another product.
with_multiples :: proc(formula: Term) -> Term {
	is_multiple :: proc(a, of: Term) -> bool {
		if !is_operation(a, z3.OP_MUL) || argument_count(a) != 2 || !is_number(argument(a, 0)) do return false
		other := argument(a, 1)
		if !is_application(other) || is_operation(other, z3.OP_ITE) || is_operation(other, z3.OP_ADD) || is_operation(other, z3.OP_MUL) do return false
		for part in subterms(a) do if part == of do return false
		return true
	}
	formula := formula
	search: for {
		for part in conjuncts(formula) do if is_operation(part, z3.OP_EQ) && is_arithmetic(argument(part, 0)) do for i in 0..<2 {
			x, y := argument(part, i), argument(part, 1 - i)
			if !is_application(x) || function_kind(function_of(x)) != z3.OP_UNINTERPRETED || !is_multiple(y, x) do continue
			formula = in_order(replaced(formula, {x}, {y}))
			continue search
		}
		return formula
	}
}

// x * y < z of whole numbers is x * y + 1 <= z of real numbers.
with_whole_products :: proc(formula: Term) -> Term {
	swaps: Swaps
	for part in subterms(formula) do if is_application(part) && argument_count(part) == 2 && !is_open(part) {
		x, y := argument(part, 0), argument(part, 1)
		if sort_in(x) != int_sort || !has_product(part) do continue
		low, high, distance := comparison(part) or_continue
		swap(&swaps, part, equal(int_to_real(x), int_to_real(y)) if distance < 0 else real_at_most(int_to_real(add(low, int_const(1)) if distance == 1 else low), int_to_real(high)))
	}
	return swapped(formula, swaps)
}

// The error of n numbers that are added up is often n - 1 times something. With m = n - 1 as the unknown number, m * (x - y) is only two
// products and not two and the x and y.
with_counts_from_one :: proc(p: ^Products, formula: Term) -> Term {
	formula := formula
	main := main_factors(p)
	is_seen: map[Term]bool
	swaps: Swaps
	for monomial in p.monomials do for factor in factors_of(monomial) do if main[factor] && !is_seen[factor] && is_operation(factor, z3.OP_TO_REAL) {
		is_seen[factor] = true
		count := argument(factor, 0)
		if !is_application(count) || argument_count(count) > 0 || is_number(count) do continue
		before := fresh_constant("before", int_sort)
		p.from_one[int_to_real(before)] = true
		swap(&swaps, count, add(before, int_const(1)))
	}
	if len(swaps.from) == 0 do return formula
	formula = normal(p, swapped(formula, swaps))
	used_once: map[Term]bool
	for call in p.used_once do used_once[normal(p, swapped(call, swaps))] = true
	p.used_once = used_once
	p.monomials, p.factors, p.seen = {}, {}, {}
	find_monomials(p, formula)
	return formula
}

// Each product of unknown numbers becomes a number with a name. For Z3's older solver 2 * x * y has nothing to do with x * y.
name_products :: proc(parts: []Term) {
	swaps: Swaps
	names: map[Term]Term
	is_seen: map[Term]bool
	for part in parts do for a in subterms(part) do if !is_seen[a] {
		is_seen[a] = true
		if !is_operation(a, z3.OP_MUL) || sort_in(a) != real_sort || is_open(a) do continue
		number, product: Term
		count := 0
		for factor in arguments(a) do if is_number(factor) do number = factor
		else {
			product = factor if product == nil else multiply(product, factor)
			count += 1
		}
		if count < 2 do continue
		if product not_in names do names[product] = fresh_constant("product", real_sort)
		swap(&swaps, a, names[product] if number == nil else multiply(number, names[product]))
	}
	for &part in parts do part = swapped(part, swaps)
}

sizes_from_above :: proc(p: ^Products) -> (sizes: map[Term]bool) {
	is_size :: proc(a: Term) -> bool { return is_application(a) && function_of(a) == verifier.real_functions[.Abs][0] }
	for bound in p.bounds do for summand in summands_of(bound.polynomial) {
		factors := factors_of(summand)
		is_positive := bound.is_equation || len(factors) > 1 || !is_operation(summand, z3.OP_MUL) || is_true(real_less(real_zero(), argument(summand, 0)))
		for factor in factors {
			if is_size(factor) && is_positive do sizes[factor] = true
			if is_application(factor) do for part in arguments(factor) do for inside in subterms(part) do if is_size(inside) do sizes[inside] = true
		}
	}
	return
}

is_needless_choice :: proc(fact: Term, both_ways: map[Term]bool) -> bool {
	if !is_operation(fact, z3.OP_OR) || argument_count(fact) != 2 do return false
	size: Term
	for i in 0..<2 {
		if !is_operation(argument(fact, i), z3.OP_EQ) do return false
		side := argument(argument(fact, i), 0)
		if !is_application(side) || function_of(side) != verifier.real_functions[.Abs][0] || size != nil && side != size do return false
		size = side
	}
	return size not_in both_ways
}

is_useful :: proc(fact: Term, main: map[Term]bool) -> bool {
	for part in subterms(fact) do if is_operation(part, z3.OP_MUL) {
		factors := factors_of(part)
		if len(factors) < 2 do continue
		is_known := false
		for factor in factors do is_known ||= main[factor]
		if !is_known do return false
	}
	return true
}

leave_out_known_bounds :: proc(p: ^Products) {
	number_in :: proc(polynomial: Term) -> Term { for summand in summands_of(polynomial) do if is_number(summand) do return summand; return real_zero() }
	rests, opposites, numbers := make([]Term, len(p.bounds)), make([]Term, len(p.bounds)), make([]Term, len(p.bounds))
	for bound, i in p.bounds {
		numbers[i] = number_in(bound.polynomial)
		rests[i] = normal(p, sub(bound.polynomial, numbers[i]))
		opposites[i] = normal(p, negated(rests[i]))
	}
	kept: [dynamic]Bound
	search: for bound, i in p.bounds {
		if !bound.is_equation do for known, j in p.bounds do if i != j && known.condition == nil && !known.is_equation {
			if rests[j] == rests[i] && (is_true(real_less(numbers[j], numbers[i])) || numbers[i] == numbers[j] && (bound.condition != nil || j < i)) do continue search
			if rests[j] == opposites[i] && bound.condition != nil && is_true(real_less(add(numbers[i], numbers[j]), real_zero())) do continue search
		}
		append(&kept, bound)
	}
	p.bounds = kept
}

in_order :: proc(a: Term) -> Term {
	if verifier.has_reals do return simplified(a)
	@(static) settings: ^z3.Params
	if settings == nil do settings = make_settings({"sort_sums", true})
	return z3.simplify_ex(z3_context, a, settings)
}

normal :: proc(p: ^Products, a: Term) -> Term { return z3.simplify_ex(z3_context, a, p.settings) }

is_arithmetic :: proc(a: Term) -> bool { sort := sort_in(a); return sort == int_sort || sort == real_sort }

terms_in_pattern :: proc(forall: Term) -> []Term {
	if ast_kind(forall) != .QUANTIFIER_AST || z3.get_quantifier_num_patterns(z3_context, forall) != 1 do return nil
	pattern := z3.get_quantifier_pattern_ast(z3_context, forall, 0)
	terms := make([]Term, z3.get_pattern_num_terms(z3_context, pattern))
	for &term, i in terms do term = z3.get_pattern(z3_context, pattern, u32(i))
	return terms
}

patterns_about_elements :: proc(forall: Term) -> (found: [][]Term) {
	MOST_VARIABLES :: 2
	if !is_forall(forall) || forall in verifier.says_elements_fit do return
	count := int(z3.get_quantifier_num_bound(z3_context, forall))
	if count > MOST_VARIABLES do return
	about: [MOST_VARIABLES][dynamic]Term
	for term in subterms(body_of(forall)) {
		if ast_kind(term) == .QUANTIFIER_AST do return
		if !is_operation(term, z3.OP_SELECT) || argument_count(term) != 2 || is_open(argument(term, 0)) || ast_kind(argument(term, 1)) != .VAR_AST do continue
		append(&about[z3.get_index_value(z3_context, argument(term, 1))], term)
	}
	ways := 0
	for terms in about[:count] {
		if len(terms) == 0 do return
		ways = max(ways, len(terms))
	}
	found = make([][]Term, ways)
	for &patterns, i in found {
		patterns = make([]Term, count)
		for &pattern, j in patterns do pattern = about[j][min(i, len(about[j]) - 1)]
	}
	return
}

patterns_about_calls :: proc(forall: Term) -> []Term {
	if ast_kind(forall) != .QUANTIFIER_AST do return nil
	patterns := terms_in_pattern(forall)
	for term in patterns do if !is_call_of_pred(term) do return nil
	return patterns
}

matches_pattern :: proc(term, pattern: Term, values: []Term) -> bool {
	if ast_kind(pattern) == .VAR_AST {
		value := &values[z3.get_index_value(z3_context, pattern)]
		if value^ == nil do value^ = term
		return value^ == term
	}
	if term == pattern do return true
	if !is_application(pattern) || !is_application(term) || function_of(term) != function_of(pattern) || argument_count(term) != argument_count(pattern) do return false
	for i in 0..<argument_count(pattern) do if !matches_pattern(argument(term, i), argument(pattern, i), values) do return false
	return true
}

is_open_declaration :: proc(declaration: ^z3.Func_Decl) -> bool {
	for pred in verifier.preds do if pred.recursive && pred.open_declaration == declaration do return true
	return false
}

instances_of_definitions :: proc(formula: Term, only_facts := false) -> (alone, together: Term) {
	Instances :: struct {
		terms: []Term,
		found, together: [dynamic]Term,
		is_found: map[Term]bool,
	}
	add_instances :: proc(all: ^Instances, patterns, values: []Term, body: Term, is_together: bool) {
		if len(patterns) == 0 {
			instance := z3.substitute_vars(z3_context, body, u32(len(values)), raw_data(values))
			if !all.is_found[instance] do append(&all.together if is_together else &all.found, instance)
			all.is_found[instance] = true
			return
		}
		for term in all.terms do if is_application(term) && function_of(term) == function_of(patterns[0]) && !is_open(term) {
			both := slice.clone(values)
			if matches_pattern(term, patterns[0], both) do add_instances(all, patterns[1:], both, body, is_together)
		}
	}
	definition_of :: proc(body, pattern: Term) -> (same: Term, is_definition: bool) {
		if !is_operation(body, z3.OP_AND) do return
		same = argument(body, 0)
		return same, is_operation(same, z3.OP_EQ) && argument(same, 0) == pattern && is_open_declaration(function_of(pattern))
	}
	MOST_INSTANCES :: 300
	all: Instances
	parts := conjuncts(formula)
	others := terms_worth_a_look(formula) if !only_facts else nil
	for round in 0..<2 {
		for is_about_definitions in ([2]bool{true, false}) {
			all.terms = slice.concatenate([][]Term{others, subterms(and(formula, all_of(all.found[:])))})
			for definition in slice.concatenate([][]Term{verifier.definitions_of_preds[:], verifier.simple_cases[:], facts_about_parts() if !is_about_definitions && !verifier.has_reals else nil}) {
				patterns := terms_in_pattern(definition)
				if len(patterns) == 0 || is_part(patterns[0]) || is_operation(patterns[0], z3.OP_SELECT) do continue
				body := body_of(definition)
				same, is_definition := definition_of(body, patterns[0])
				if is_definition != is_about_definitions do continue
				if is_definition && (round == 1 || only_facts) do body = same
				is_together := len(patterns) > 1 && !is_changed_part(patterns[0])
				add_instances(&all, patterns, make([]Term, z3.get_quantifier_num_bound(z3_context, definition)), body, is_together)
			}
			if !is_about_definitions && !verifier.has_reals do for part in parts do if len(all.found) < MOST_INSTANCES {
				for patterns in patterns_about_elements(part) do add_instances(&all, patterns, make([]Term, z3.get_quantifier_num_bound(z3_context, part)), body_of(part), false)
				if patterns := patterns_about_calls(part); len(patterns) > 0 do add_instances(&all, patterns, make([]Term, z3.get_quantifier_num_bound(z3_context, part)), body_of(part), false)
			}
		}
	}
	return all_of(all.found[:]), all_of(all.together[:])
}

terms_worth_a_look :: proc(formula: Term) -> []Term {
	MOST_TERMS :: 12
	found: [dynamic]Term
	terms := subterms(formula)
	is_there: map[Term]bool
	for term in terms do is_there[term] = true
	for pred in verifier.preds do for position in pred.grows_with do for call in terms {
		if !is_application(call) || function_of(call) != pred.open_declaration || is_open(call) do continue
		for element in terms do if is_operation(element, z3.OP_SELECT) && argument_count(element) == 2 && !is_open(element) {
			args := make([]Term, argument_count(call))
			copy(args, arguments(call))
			if !slice.contains(args, argument(element, 0)) do continue
			args[position] = in_order(add(argument(element, 1), int_const(1)))
			term := apply(pred.open_declaration, ..args)
			if !is_there[term] && len(found) < MOST_TERMS do append(&found, term)
			is_there[term] = true
		}
	}
	return found[:]
}

// Each pred!closed that is there as pred!open too becomes that one. The calls of others are only used once, if nothing else is known about
// them.
with_known_calls :: proc(p: ^Products, formula: Term) -> Term {
	is_there: map[Term]bool
	open_of: map[^z3.Func_Decl]^z3.Func_Decl
	for pred in verifier.preds do if pred.recursive && pred.open_declaration != nil do open_of[pred.closed_declaration] = pred.open_declaration
	for theorem in verifier.procs do if theorem.open_declaration != nil && theorem.closed_declaration != nil do open_of[theorem.closed_declaration] = theorem.open_declaration
	for part in subterms(formula) do is_there[part] = true
	swaps: Swaps
	for part in subterms(formula) do if is_application(part) && function_of(part) in open_of {
		other := apply(open_of[function_of(part)], ..arguments(part))
		if other in is_there do swap(&swaps, part, other)
		else do p.used_once[part] = true
	}
	return swapped(formula, swaps)
}

is_open :: proc(a: Term) -> bool { for part in subterms(a) do if ast_kind(part) != .APP_AST && ast_kind(part) != .NUMERAL_AST do return true; return false }

without_cases :: proc(formula: Term) -> Term {
	swaps: Swaps
	for part in subterms(formula) do if is_operation(part, z3.OP_ITE) && is_arithmetic(part) && !is_open(part) do swap(&swaps, part, fresh_constant("case", sort_in(part)))
	all := swapped(formula, swaps)
	for part, i in swaps.from {
		condition := swapped(argument(part, 0), swaps)
		x, y := swapped(argument(part, 1), swaps), swapped(argument(part, 2), swaps)
		all = and(all, and(implies(condition, equal(swaps.to[i], x)), implies(not(condition), equal(swaps.to[i], y))))
	}
	return all
}

find_monomials :: proc(p: ^Products, a: Term) {
	if p.seen[a] do return
	p.seen[a] = true
	if !is_application(a) do return
	for part in arguments(a) do find_monomials(p, part)
	if !is_operation(a, z3.OP_MUL) || is_open(a) do return
	factors := factors_of(a)
	if len(factors) < 2 || sort_in(a) != real_sort do return
	append(&p.monomials, a)
	for factor in factors do p.factors[factor] = true
}

factors_of :: proc(a: Term) -> []Term {
	if !is_operation(a, z3.OP_MUL) do return slice.clone([]Term{a}) if !is_number(a) else nil
	factors: [dynamic]Term
	for part in arguments(a) do append(&factors, ..factors_of(part))
	return factors[:]
}

summands_of :: proc(a: Term) -> []Term { return arguments(a) if is_operation(a, z3.OP_ADD) else slice.clone([]Term{a}) }

find_bounds :: proc(p: ^Products, a: Term, above: Term, is_positive: bool, is_top := true) {
	if !is_application(a) do return
	kind := function_kind(function_of(a))
	switch kind {
	case z3.OP_NOT: find_bounds(p, argument(a, 0), above, !is_positive, is_top)
	case z3.OP_AND, z3.OP_OR:
		stays := is_top && (kind == z3.OP_AND) == is_positive
		for part in arguments(a) do find_bounds(p, part, above, is_positive, stays)
	case z3.OP_IMPLIES:
		find_bounds(p, argument(a, 0), above, !is_positive, false)
		find_bounds(p, argument(a, 1), above, is_positive, false)
	case z3.OP_ITE: for i in 0..<3 do for sign in ([2]bool{true, false}) do find_bounds(p, argument(a, i), above, sign, false)
	case z3.OP_LE, z3.OP_GE, z3.OP_LT, z3.OP_GT, z3.OP_EQ, z3.OP_IFF:
		x, y := argument(a, 0), argument(a, 1)
		if !is_arithmetic(x) {
			if sort_in(x) == bool_sort do for sign in ([2]bool{true, false}) {
				find_bounds(p, x, above, sign, false)
				find_bounds(p, y, above, sign, false)
			}
			return
		}
		if is_open(a) || kind == z3.OP_EQ && !is_positive do return
		if len(p.used_once) > 0 do for part in subterms(a) do if p.used_once[part] do return
		if kind == z3.OP_GE || kind == z3.OP_GT do x, y = y, x
		is_strict := kind == z3.OP_LT || kind == z3.OP_GT
		if !is_positive do x, y, is_strict = y, x, !is_strict
		difference := sub(y, x)
		if sort_in(x) == int_sort {
			if is_strict do difference = sub(difference, int_const(1))
			difference, is_strict = int_to_real(difference), false
		}
		bound := Bound{polynomial = normal(p, difference), is_equation = kind == z3.OP_EQ, is_strict = is_strict}
		if !is_top do bound.condition = a if is_positive else not(a)
		if is_number(bound.polynomial) do return
		if position, is_known := p.known[bound.polynomial]; is_known {
			known := &p.bounds[position]
			if known.is_equation == bound.is_equation {
				if is_top do known.condition = nil
				return
			}
		}
		p.known[bound.polynomial] = len(p.bounds)
		append(&p.bounds, bound)
	}
}

describe :: proc(p: ^Products, bound: ^Bound) {
	atoms: [dynamic]Term
	is_linear, has_factors_only := true, true
	for summand in summands_of(bound.polynomial) {
		parts := factors_of(summand)
		if len(parts) == 1 do append(&atoms, parts[0])
		if len(parts) > 1 do is_linear = false
		has_factors_only &&= len(parts) == 0 || p.factors[parts[0]]
	}
	bound.atoms = atoms[:]
	if is_linear && has_factors_only do bound.factors = bound.atoms
	bound.is_sign = len(bound.factors) == 1 && !bound.is_equation
}

add_product :: proc(p: ^Products, bounds: []Bound, product: Term) {
	if len(p.found) >= MOST_PRODUCTS do return
	polynomial := normal(p, product)
	if is_number(polynomial) || p.is_found[polynomial] do return
	is_equation, is_always, is_strict := false, true, true
	for bound in bounds {
		is_equation ||= bound.is_equation
		is_always &&= bound.condition == nil
		is_strict &&= bound.is_strict
	}
	if is_always do p.is_found[polynomial] = true
	fact := real_less(real_zero(), polynomial) if is_strict && !is_equation else real_at_most(real_zero(), polynomial)
	if is_equation do fact = and(fact, real_at_most(polynomial, real_zero())) // for Z3 x * y = 0 is x = 0 or y = 0, and the product is gone
	#reverse for bound in bounds do if bound.condition != nil do fact = implies(bound.condition, fact)
	if p.is_found[fact] do return
	p.is_found[fact] = true
	append(&p.found, fact)
}

// Some factors such that everything is linear if they are known: with i * x, i * y and i * i that is only i.
main_factors :: proc(p: ^Products) -> (main: map[Term]bool) {
	for {
		most: Term
		count: map[Term]int
		for monomial in p.monomials {
			others := 0
			for factor in factors_of(monomial) do others += 0 if main[factor] else 1
			if others > 1 do for factor in factors_of(monomial) do if !main[factor] do count[factor] += 1
		}
		for monomial in p.monomials do for factor in factors_of(monomial) do if count[factor] > 0 {
			value := 2 * count[factor] + int(is_operation(factor, z3.OP_TO_REAL))
			if most == nil || value > 2 * count[most] + int(is_operation(most, z3.OP_TO_REAL)) do most = factor
		}
		if most == nil do return
		main[most] = true
	}
}

// Two bounds are only multiplied if there is something in both of them whose product is known already. In two rounds: with i * s and s = t
// + x there is i * x, and then also x > 0 is worth it.
multiply_bounds :: proc(p: ^Products, main: map[Term]bool) {
	ROUNDS :: 8
	has_only :: proc(bound: Bound, factors: map[Term]bool) -> bool {
		for factor in bound.factors do if !factors[factor] do return false
		return len(bound.factors) > 0
	}
	is_index :: proc(bound: Bound) -> bool { return is_operation(bound.factors[0], z3.OP_TO_REAL) }
	Pairs :: map[[2]Term]bool
	fits :: proc(pairs: Pairs, a, b: Bound) -> bool { for x in a.atoms do for y in b.atoms do if pairs[{x, y}] do return true; return false }
	pairs: Pairs
	for monomial in p.monomials {
		factors := factors_of(monomial)
		for x, i in factors do for y, j in factors do if i != j do pairs[{x, y}] = true
	}
	signs, linear: [dynamic]Bound
	is_split: map[Term]bool
	for bound in p.bounds do if bound.is_sign && bound.condition == nil && has_only(bound, main) && p.from_one[bound.factors[0]] {
		i := bound.factors[0]
		if bound.polynomial != normal(p, add(i, real_one())) do continue
		is_split[bound.polynomial] = true
		is_empty, is_more := equal(argument(i, 0), int_const(-1)), at_most(int_const(0), argument(i, 0))
		for monomial in p.monomials do if factors := factors_of(monomial); !is_number(argument(monomial, 0)) {
			at := slice.linear_search(factors, i) or_continue
			rest := real_one()
			for factor, j in factors do if j != at do rest = multiply(rest, factor)
			append(&p.found, implies(is_empty, equal(monomial, negated(normal(p, rest)))))
		}
		append(&signs, Bound{polynomial = i, condition = is_more, factors = bound.factors, atoms = bound.factors, is_sign = true})
	}
	has_sign: map[Term]bool
	for bound in p.bounds do if bound.is_sign && bound.condition == nil do has_sign[bound.factors[0]] = true
	for bound in p.bounds do if has_only(bound, main) && !bound.is_equation {
		if bound.is_sign && has_sign[bound.factors[0]] && (bound.condition != nil || is_split[bound.polynomial]) do continue
		if is_limit_of_type(bound) do continue
		append(&signs if bound.is_sign else &linear, bound)
	}
	for a, i in linear do for b in linear[i:] do if fits(pairs, a, b) do add_product(p, {a, b}, multiply(a.polynomial, b.polynomial))
	for a in linear do for b in p.bounds do if (b.is_sign || a.condition == nil && is_index(a)) && fits(pairs, a, b) do add_product(p, {a, b}, multiply(a.polynomial, b.polynomial))
	is_done: map[[2]int]bool
	for round in 0..<ROUNDS {
		new_pairs: [dynamic][2]Term
		for a, i in signs do if round == 0 || is_index(a) do for b, j in p.bounds do if !is_done[{i, j}] && fits(pairs, a, b) {
			is_done[{i, j}] = true
			add_product(p, {a, b}, multiply(a.polynomial, b.polynomial))
			for atom in b.atoms do append(&new_pairs, [2]Term{a.atoms[0], atom})
		}
		if len(new_pairs) == 0 do break
		for pair in new_pairs do pairs[pair], pairs[{pair[1], pair[0]}] = true, true
	}
	for a, i in signs do for b, k in signs[i:] do if a.factors[0] == b.factors[0] && is_index(a) {
		both := multiply(a.polynomial, b.polynomial)
		for c, j in p.bounds do if is_done[{i, j}] || is_done[{i + k, j}] do add_product(p, {a, b, c}, multiply(both, c.polynomial))
	}
}

is_limit_of_type :: proc(bound: Bound) -> bool {
	for summand in summands_of(bound.polynomial) do if is_number(summand) do return is_true(real_at_most(real_number("576460752303423488"), summand))
	return false
}

// After a loop i <= n and not i < n are known. Then n takes the place of i, so that i * x and n * x are the same.
with_equal_numbers :: proc(formula: Term) -> Term {
	is_at_most: map[[2]Term]bool
	formula := formula
	for part in conjuncts(formula) {
		low, high, distance := known_comparison(part) or_continue
		if distance != 0 do continue
		is_at_most[{low, high}] = true
		if !is_at_most[{high, low}] || low == high do continue
		if !is_application(low) || argument_count(low) > 0 || is_number(low) do low, high = high, low
		if is_application(low) && argument_count(low) == 0 && !is_number(low) do formula = replaced(formula, {low}, {high})
	}
	return formula
}

has_product :: proc(formula: Term) -> bool {
	for part in subterms(revealed(formula)) do if is_operation(part, z3.OP_MUL) && is_arithmetic(part) {
		if slice.count_proc(arguments(part), is_number) < argument_count(part) - 1 do return true
	}
	return false
}
