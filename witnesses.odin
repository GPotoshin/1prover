package main

import "core:slice"
import "z3"

/*
For 'exists a, b :: a * x + b * y == u' somebody has to think of an a and a b. Z3 would only try what is already there, but often they can
be calculated from the equations that are known:

	u == v * q + r,  v == c * x + d * y,  r == e * x + f * y          so a is c * q + e, and b is d * q + f

Here u is the sum of the first equation, q times the second one and the third one, and of products with x or y. To find the numbers in such a
sum is a system of linear equations: each monomial like c * x * q has to disappear if neither x nor y is in it. It's the same for 'd divides
n', which is 'exists k :: n == d * k', and for whether a number is even.

Nothing here has to be believed. What Z3 gets to know is that the exists is true if its body is true for the values that were found, and that
an equation is still true if both sides are multiplied.
*/

Summand :: struct { monomial: u64, n, d: i64 } // n / d times up to four atoms, 16 bits for each of them
Polynomial :: []Summand // in order, and none of them is 0

Equation :: struct {
	left, right, condition: Term,
	polynomial: Polynomial,
	path: []Turn, // where it is in the formula, nothing if it is always true
}

Algebra :: struct {
	atoms: [dynamic]Term, // atom 0 isn't used
	places: map[Term]u64,
	equations: [dynamic]Equation,
	is_too_hard: bool,
	products: map[u64]Term, // the names of the monomials with more than one atom
}

// What is left of an equation, and how often each equation with each atom was added for that
Combined :: struct { sum, uses: Polynomial, pivot: u64 }

// One of the parts of an and, or of an or
Turn :: struct { whole, part: int, is_or: bool }

MOST_EQUATIONS :: 40
MOST_PRODUCTS_TO_TRY :: 200

atoms_in :: proc(monomial: u64) -> (atoms: [4]u64) {
	for &atom, i in atoms do atom = monomial >> (16 * uint(i)) & 0xffff
	return
}

is_atom_in :: proc(monomial, atom: u64) -> bool { atoms := atoms_in(monomial); return slice.contains(atoms[:], atom) }

joined_atoms :: proc(g: ^Algebra, a, b: u64) -> (monomial: u64) {
	parts: [8]u64
	first, second := atoms_in(a), atoms_in(b)
	copy(parts[:4], first[:])
	copy(parts[4:], second[:])
	slice.reverse_sort(parts[:])
	if parts[4] != 0 do g.is_too_hard = true
	for atom, i in parts[:4] do monomial |= atom << (16 * uint(i))
	return
}

without_atom :: proc(monomial, atom: u64) -> (rest: u64) {
	is_gone := false
	at: uint
	for part in atoms_in(monomial) {
		if part == atom && !is_gone do is_gone = true
		else do rest, at = rest | part << at, at + 16
	}
	return
}

// What has to be multiplied with b for a
quotient_of :: proc(a, b: u64) -> (rest: u64, ok: bool) {
	rest = a
	for atom, i in atoms_in(b) do if atom != 0 {
		if !is_atom_in(rest, atom) do return
		rest = without_atom(rest, atom)
	}
	return rest, b != 0 || a == 0
}

// a + b * n / d
combined :: proc(g: ^Algebra, a, b: Polynomial, n: i64 = 1, d: i64 = 1) -> Polynomial {
	sum: [dynamic]Summand
	i, j := 0, 0
	for i < len(a) || j < len(b) {
		if j == len(b) || i < len(a) && a[i].monomial < b[j].monomial {
			append(&sum, a[i])
			i += 1
			continue
		}
		one := Summand{b[j].monomial, 0, 1}
		if i < len(a) && a[i].monomial == b[j].monomial do one, i = a[i], i + 1
		top, bottom := i128(one.n) * i128(b[j].d) * i128(d) + i128(b[j].n) * i128(n) * i128(one.d), i128(one.d) * i128(b[j].d) * i128(d)
		x, y := abs(top), abs(bottom)
		for y != 0 do x, y = y, x % y
		if bottom < 0 do x = -x
		top, bottom = top / x, bottom / x
		if abs(top) > 1 << 40 || bottom > 1 << 20 do g.is_too_hard = true
		if top != 0 do append(&sum, Summand{one.monomial, i64(top), i64(bottom)})
		j += 1
	}
	return sum[:]
}

times :: proc(g: ^Algebra, a: Polynomial, monomial: u64, n: i64 = 1, d: i64 = 1) -> Polynomial {
	product := combined(g, nil, a, n, d)
	for &one in product do one.monomial = joined_atoms(g, one.monomial, monomial)
	slice.sort_by(product, proc(a, b: Summand) -> bool { return a.monomial < b.monomial })
	return product
}

atom_of :: proc(g: ^Algebra, a: Term) -> u64 {
	if a not_in g.places {
		if len(g.atoms) == 0 do append(&g.atoms, nil)
		g.places[a] = u64(len(g.atoms))
		append(&g.atoms, a)
	}
	return g.places[a]
}

polynomial_of :: proc(g: ^Algebra, a: Term) -> (sum: Polynomial) {
	n, is_known := known_number(a)
	switch {
	case is_known: return combined(g, nil, {{0, n, 1}})
	case is_operation(a, z3.OP_ADD): for part in arguments(a) do sum = combined(g, sum, polynomial_of(g, part))
	case is_operation(a, z3.OP_SUB): for part, i in arguments(a) do sum = combined(g, sum, polynomial_of(g, part), 1 if i == 0 else -1)
	case is_operation(a, z3.OP_UMINUS): return combined(g, nil, polynomial_of(g, argument(a, 0)), -1)
	case is_operation(a, z3.OP_MUL) || is_hidden_product(a):
		sum = slice.clone(Polynomial{{0, 1, 1}})
		for part in arguments(a) {
			product: Polynomial
			for one in polynomial_of(g, part) do product = combined(g, product, times(g, sum, one.monomial, one.n, one.d))
			sum = product
		}
	case: return slice.clone(Polynomial{{atom_of(g, a), 1, 1}})
	}
	return
}

term_of :: proc(g: ^Algebra, sum: Polynomial) -> Term {
	all := i64(1)
	for one in sum do all = all / gcd(all, one.d) * one.d
	term := int_const(0)
	for one in sum {
		product := int_const(one.n * (all / one.d))
		for atom in atoms_in(one.monomial) do if atom != 0 do product = multiply(product, g.atoms[atom])
		term = add(term, product)
	}
	return term if all == 1 else z3.mk_div(z3_context, term, int_const(all))
}

gcd :: proc(a, b: i64) -> i64 { return a if b == 0 else gcd(b, a % b) }

add_equation :: proc(g: ^Algebra, left, right: Term, path: []Turn = nil, condition := true_formula) {
	if len(g.equations) == MOST_EQUATIONS do return
	left, right := tidy(left), tidy(right)
	polynomial := combined(g, polynomial_of(g, left), polynomial_of(g, right), -1)
	is_new := !g.is_too_hard && len(polynomial) > 0 && polynomial[len(polynomial)-1].monomial != 0
	for other in g.equations do is_new &&= !slice.equal(other.polynomial, polynomial)
	if is_new do append(&g.equations, Equation{left, right, condition, polynomial, slice.clone(path)})
	g.is_too_hard = false
}

// What a / b and a % b have to do with a
add_quotients :: proc(g: ^Algebra) {
	for i := 1; i < len(g.atoms); i += 1 do for part in subterms(g.atoms[i]) do if is_operation(part, z3.OP_IDIV) || is_operation(part, z3.OP_MOD) {
		a, b := argument(part, 0), argument(part, 1)
		if part == g.atoms[i] do add_equation(g, a, add(multiply(b, z3.mk_div(z3_context, a, b)), z3.mk_mod(z3_context, a, b)), nil, not(equal(b, int_const(0))))
		quotient, rest := tidy(towards_zero(z3.mk_div, a, b)), tidy(towards_zero(z3.mk_mod, a, b))
		if g.atoms[i] == quotient || g.atoms[i] == rest do add_equation(g, a, add(multiply(b, quotient), rest), nil, not(equal(b, int_const(0))))
	}
}

// Whether a number is even is often known, but only by all of these facts together.
add_known_rests :: proc(g: ^Algebra, parts: ^[dynamic]Term) {
	MOST :: 4
	facts := true_formula
	for part in parts do if !contains_quantifier(part) && !has_product(part) do facts = and(facts, part)
	for atom in slice.clone(g.atoms[:]) do if atom != nil && is_operation(atom, z3.OP_MOD) {
		if by, is_known := known_number(argument(atom, 1)); is_known && by <= MOST do for rest in 0..<by do if says := equal(atom, int_const(rest)); quick_check(and(facts, not(says)), nil, 20) == .L_FALSE {
			append(parts, says)
			add_equation(g, atom, int_const(rest))
			break
		}
	}
}

// The values for 'unknown' that make an equation true, and what has to be known about products for that
solution_of :: proc(known: Algebra, equation: Term, unknown: []Term, may_use: []bool, names: ^Swaps) -> (solutions: [][]Term, facts: Term, ok: bool) {
	g := known
	g.atoms, g.equations = slice.clone_to_dynamic(known.atoms[:]), slice.clone_to_dynamic(known.equations[:])
	g.places = make(map[Term]u64)
	for atom, i in g.atoms do if i > 0 do g.places[atom] = u64(i)
	whole := combined(&g, polynomial_of(&g, tidy(argument(equation, 0))), polynomial_of(&g, tidy(argument(equation, 1))), -1)
	places := make([]u64, len(unknown))
	for &place, i in places do place = atom_of(&g, unknown[i])
	for atom, i in g.atoms[1:] do if !slice.contains(places, u64(i + 1)) do for value in unknown do if contains(atom, value) do return
	rest: Polynomial
	factors := make([]Polynomial, len(unknown))
	for one in whole {
		count, at := 0, 0
		for atom in atoms_in(one.monomial) do if i, is_unknown := slice.linear_search(places, atom); is_unknown && atom != 0 do count, at = count + 1, i
		if count > 1 do return
		if count == 0 do rest = combined(&g, rest, {one})
		else do factors[at] = combined(&g, factors[at], {{without_atom(one.monomial, places[at]), one.n, one.d}})
	}
	add_quotients(&g)
	facts = true_formula
	if g.is_too_hard do return
	// If one of them is multiplied with a number, that is all there is to calculate.
	for factor, i in factors do if len(factor) == 1 && factor[0].monomial == 0 {
		values := make([]Term, len(unknown))
		for &value in values do value = int_const(0)
		values[i] = term_of(&g, combined(&g, nil, rest, -factor[0].d, factor[0].n))
		return slice.clone([][]Term{values}), facts, true
	}
	divisors := make([]Summand, len(unknown))
	for factor, i in factors do if len(factor) > 0 {
		if divisors[i] = factor[0]; len(factor) == 1 && without_atom(factor[0].monomial, factor[0].monomial & 0xffff) == 0 do continue
		name := term_of(&g, factor)
		divisors[i] = {atom_of(&g, name), 1, 1}
		append(&g.equations, Equation{name, name, true_formula, combined(&g, {divisors[i]}, factor, -1), nil})
	}
	pivot_of :: proc(sum: Polynomial, divisors: []Summand) -> u64 {
		search: #reverse for one in sum {
			for divisor in divisors do if divisor.n != 0 && is_atom_in(one.monomial, divisor.monomial) do continue search
			return one.monomial + 1
		}
		return 0
	}
	reduced :: proc(g: ^Algebra, one: Combined, by: []Combined) -> Combined {
		one := one
		for other in by {
			at, is_there := slice.binary_search_by(one.sum, other.pivot - 1, proc(a: Summand, b: u64) -> slice.Ordering { return .Less if a.monomial < b else .Greater if a.monomial > b else .Equal })
			if !is_there do continue
			place, _ := slice.binary_search_by(other.sum, other.pivot - 1, proc(a: Summand, b: u64) -> slice.Ordering { return .Less if a.monomial < b else .Greater if a.monomial > b else .Equal })
			n, d := -one.sum[at].n * other.sum[place].d, one.sum[at].d * other.sum[place].n
			one.sum, one.uses = combined(g, one.sum, other.sum, n, d), combined(g, one.uses, other.uses, n, d)
			if g.is_too_hard do return one
		}
		return one
	}
	// An equation is only of use times what makes one of its monomials into one that is still there. That brings new ones.
	basis: [dynamic]Combined
	wanted: [dynamic]u64
	is_tried: map[u64]bool
	want :: proc(wanted: ^[dynamic]u64, sum: Polynomial, divisors: []Summand) {
		search: for one in sum {
			for divisor in divisors do if divisor.n != 0 && is_atom_in(one.monomial, divisor.monomial) do continue search
			add_once(wanted, one.monomial)
		}
	}
	want(&wanted, rest, divisors)
	for at := 0; at < len(wanted); at += 1 do for one, i in g.equations do if i >= len(may_use) || may_use[i] do for part in one.polynomial {
		multiplier := quotient_of(wanted[at], part.monomial) or_continue
		use := u64(i) << 48 | multiplier
		if len(is_tried) == MOST_PRODUCTS_TO_TRY || is_tried[use] || multiplier >> 48 != 0 do continue
		is_tried[use] = true
		product := times(&g, one.polynomial, multiplier)
		next := reduced(&g, {sum = product, uses = slice.clone(Polynomial{{use, 1, 1}})}, basis[:])
		next.pivot = pivot_of(next.sum, divisors)
		if !g.is_too_hard do want(&wanted, product, divisors)
		if next.pivot != 0 && !g.is_too_hard do append(&basis, next)
		g.is_too_hard = false
	}
	last := reduced(&g, {sum = rest}, basis[:])
	if g.is_too_hard || pivot_of(last.sum, divisors) != 0 do return
	quotients := make([]Polynomial, len(unknown))
	for one in last.sum do for divisor, i in divisors do if divisor.n != 0 && is_atom_in(one.monomial, divisor.monomial) {
		quotients[i] = combined(&g, quotients[i], {{without_atom(one.monomial, divisor.monomial), one.n, one.d}}, -divisor.d, divisor.n)
		break
	}
	// With a / 2 for x in x * c + y * d it could also be (a + d) / 2, and c / 2 less for y. One of them is a whole number more often.
	parts := i64(1)
	for quotient in quotients do for one in quotient do parts = parts / gcd(parts, one.d) * one.d
	if parts > 4 do return
	Rounded :: struct { value: Term, divisor: Summand }
	all: [dynamic][]Term
	rounded: [dynamic]Rounded
	for part in 0..<(parts if len(unknown) == 2 && divisors[0].n != 0 && divisors[1].n != 0 else 1) {
		values := make([]Term, len(unknown))
		for quotient, i in quotients {
			quotient := quotient
			if part > 0 do quotient = combined(&g, quotient, {divisors[1 - i]}, part if i == 0 else -part, parts)
			values[i] = term_of(&g, quotient)
			if is_operation(values[i], z3.OP_IDIV) do append(&rounded, Rounded{values[i], divisors[i]})
		}
		append(&all, values)
	}
	// Z3 calculates better with a name than with an if or a rest.
	for one in rounded {
		atom_of(&g, one.value)
		atom_of(&g, z3.mk_mod(z3_context, argument(one.value, 0), argument(one.value, 1)))
	}
	for atom in g.atoms[1:] do if (!is_application(atom) || argument_count(atom) > 0) && !slice.contains(names.from[:], atom) do swap(names, atom, fresh_constant("part", int_sort))
	for values in all do for &value in values do value = swapped(value, names^)
	add_fact :: proc(facts: ^Term, names: Swaps, condition, left, right, factor: Term) {
		facts^ = and(facts^, swapped(implies(condition, equal(multiply(factor, left), multiply(factor, right))), names))
	}
	for use in last.uses {
		one, multiplier := g.equations[use.monomial >> 48], use.monomial & (1 << 48 - 1)
		if one.left == one.right || multiplier == 0 && one.condition == true_formula do continue
		condition := one.condition if one.condition != true_formula else equal(one.left, one.right)
		add_fact(&facts, names^, condition, one.left, one.right, term_of(&g, {{multiplier, 1, 1}}))
	}
	for one in rounded {
		whole, by := argument(one.value, 0), argument(one.value, 1)
		rest, divisor := z3.mk_mod(z3_context, whole, by), term_of(&g, {{one.divisor.monomial, 1, 1}})
		add_fact(&facts, names^, true_formula, whole, add(multiply(by, one.value), rest), int_const(1))
		times_rest := fresh_constant("part", int_sort) // divisor * rest
		add_fact(&facts, names^, true_formula, multiply(divisor, whole), add(multiply(by, multiply(divisor, one.value)), times_rest), int_const(1))
		for i in 0..<parts do facts = and(facts, implies(equal(swapped(rest, names^), int_const(i)), equal(times_rest, swapped(multiply(int_const(i), divisor), names^))))
	}
	return all[:], facts, true
}

// 'exists k :: n == d * k' and the like: one of the variables is multiplied with something. That could be the variable of a quantifier around it.
is_question :: proc(a: Term) -> bool {
	if ast_kind(a) != .QUANTIFIER_AST || count_of(a) > 4 do return false
	for i in 0..<count_of(a) do if z3.get_quantifier_bound_sort(z3_context, a, u32(i)) != int_sort do return false
	is_own :: proc(a: Term, count: int) -> bool { return ast_kind(a) == .VAR_AST && int(z3.get_index_value(z3_context, a)) < count }
	is_multiplied :: proc(a: Term, count: int) -> bool {
		if !is_application(a) || is_number(a) do return false
		parts := arguments(a)
		if is_operation(a, z3.OP_MUL) || is_hidden_product(a) {
			has_variable, has_factor := false, false
			for part in parts {
				has_variable ||= is_own(part, count)
				is_factor := part != int_const(-1)
				for inside in subterms(part) do is_factor &&= !is_own(inside, count)
				has_factor ||= is_factor
			}
			if has_variable && has_factor do return true
		} else if !is_operation(a, z3.OP_ADD) && !is_operation(a, z3.OP_SUB) && !is_operation(a, z3.OP_UMINUS) do return false
		for part in parts do if is_multiplied(part, count) do return true
		return false
	}
	for part in subterms(body_of(a)) do if is_operation(part, z3.OP_EQ) && sort_in(argument(part, 0)) == int_sort {
		if is_multiplied(argument(part, 0), count_of(a)) || is_multiplied(argument(part, 1), count_of(a)) do return true
	}
	return false
}

has_question :: proc(a: Term) -> bool {
	if !contains_quantifier(a) do return false
	if ast_kind(a) == .QUANTIFIER_AST do return is_question(a) || has_question(body_of(a))
	for part in subterms(a) do if ast_kind(part) == .QUANTIFIER_AST && has_question(part) do return true
	return false
}

// Gives a name to each value that is said to be there, in the parts that are about such questions. 'values' are the ones that a question is for.
with_names_for_values :: proc(a: Term, is_true: bool, values: ^[dynamic]Term) -> Term {
	return with_new_parts(a, is_true, values, proc(values: ^[dynamic]Term, a: Term, is_true: bool) -> (Term, bool) {
		if !has_question(a) do return a, true
		if ast_kind(a) != .QUANTIFIER_AST || z3.is_quantifier_forall(z3_context, a) == is_true do return a, false
		names := constants_for(a)
		if contains_quantifier(body_of(a)) do for name in names do if sort_in(name) == int_sort do append(values, name)
		return with_names_for_values(body_for(a, names), is_true, values), true
	})
}

// Replaces parts of a formula. 'is_true' says if it is made weaker by a weaker part, or stronger, because there is a 'not' around it.
with_new_parts :: proc(a: Term, is_true: bool, data: ^$T, replace: proc(data: ^T, a: Term, is_true: bool) -> (new: Term, is_done: bool)) -> Term {
	if new, is_done := replace(data, a, is_true); is_done do return new
	switch {
	case is_operation(a, z3.OP_NOT): return not(with_new_parts(argument(a, 0), !is_true, data, replace))
	case is_operation(a, z3.OP_IMPLIES): return implies(with_new_parts(argument(a, 0), !is_true, data, replace), with_new_parts(argument(a, 1), is_true, data, replace))
	case is_operation(a, z3.OP_AND), is_operation(a, z3.OP_OR):
		parts := arguments(a)
		for &part in parts do part = with_new_parts(part, is_true, data, replace)
		return all_of(parts) if is_operation(a, z3.OP_AND) else z3.mk_or(z3_context, u32(len(parts)), raw_data(parts))
	}
	return a
}

// Every product gets a name, so that the rest is linear. Z3 can't search for anything else about products then, but it also doesn't have to.
with_named_products :: proc(g: ^Algebra, a: Term) -> Term {
	operation := function_kind(function_of(a)) if is_application(a) else 0
	switch operation {
	case z3.OP_AND, z3.OP_OR, z3.OP_NOT, z3.OP_IMPLIES:
		parts := arguments(a)
		for &part in parts do part = with_named_products(g, part)
		return apply(function_of(a), ..parts)
	case z3.OP_EQ, z3.OP_LE, z3.OP_GE, z3.OP_LT, z3.OP_GT: if sort_in(argument(a, 0)) == int_sort && has_product(a) {
		g.is_too_hard = false
		sum := combined(g, polynomial_of(g, argument(a, 0)), polynomial_of(g, argument(a, 1)), -1)
		if g.is_too_hard do return a
		term := int_const(0)
		for one in sum {
			atoms := atoms_in(one.monomial)
			if atoms[1] != 0 && one.monomial not_in g.products do g.products[one.monomial] = fresh_constant("product", int_sort)
			product := g.products[one.monomial] if atoms[1] != 0 else g.atoms[atoms[0]] if atoms[0] != 0 else int_const(1)
			term = add(term, multiply(int_const(one.n), product))
		}
		return apply(function_of(a), term, int_const(0))
	}
	}
	return a
}

// x * y has a sign, and isn't smaller than x or y except for 0.
sizes_of_products :: proc(g: ^Algebra) -> []Term {
	facts: [dynamic]Term
	zero := int_const(0)
	monomials, _ := slice.map_keys(g.products)
	slice.sort(monomials)
	for monomial in monomials do if atoms := atoms_in(monomial); atoms[2] == 0 {
		product, x, y := g.products[monomial], g.atoms[atoms[0]], g.atoms[atoms[1]]
		append(&facts, implies(or(equal(x, zero), equal(y, zero)), equal(product, zero)))
		for signs in ([4][2]bool{{true, true}, {true, false}, {false, true}, {false, false}}) {
			size :: proc(a: Term, is_positive: bool) -> Term { return a if is_positive else sub(int_const(0), a) }
			a, b, all := size(x, signs[0]), size(y, signs[1]), size(product, signs[0] == signs[1])
			append(&facts, implies(and(less(zero, a), less(zero, b)), and(at_most(a, all), at_most(b, all))))
		}
	}
	return facts[:]
}

with_answers :: proc(a: Term, is_true: bool, answers: ^map[Term]Term) -> Term {
	return with_new_parts(a, is_true, answers, proc(answers: ^map[Term]Term, a: Term, is_true: bool) -> (Term, bool) {
		return answers[a], a in answers && is_true == z3.is_quantifier_forall(z3_context, a)
	})
}

// The same thing in the same words: a <= b and 0 <= b - a are both b - a >= 0.
tidy :: proc(a: Term) -> Term {
	@(static) settings: ^z3.Params
	if settings == nil do settings = make_settings({"arith_lhs", true}, {"arith_ineq_lhs", true})
	return z3.simplify_ex(z3_context, a, settings)
}

// What the formula says decides which case of x if a <= b else y is the right one.
with_known_conditions :: proc(formula: Term) -> Term {
	parts := conjuncts(tidy(formula))
	known: Swaps
	is_source := make([]bool, len(parts))
	for part, i in parts {
		is_not := is_operation(part, z3.OP_NOT)
		says := argument(part, 0) if is_not else part
		if !is_operation(says, z3.OP_LE) && !is_operation(says, z3.OP_GE) || has_case(says) do continue
		is_source[i] = true
		swap(&known, says, false_formula if is_not else true_formula)
		zero := int_const(0)
		less, more := sub(zero, argument(says, 0)), sub(zero, argument(says, 1)) // -a >= -b, which could also be there
		if sort_in(less) == int_sort do swap(&known, tidy(at_most(more, less) if is_operation(says, z3.OP_LE) else at_most(less, more)), known.to[len(known.to)-1])
	}
	for &part, i in parts do if !is_source[i] do part = tidy(swapped(part, known))
	return all_of(parts[:])
}

// Without the question itself less is known, but nothing else is tried for it either. 'is_weaker' says that this was done: then only a proof
// means something.
with_solved_questions :: proc(formula: Term, keeps_questions: bool) -> (result: Term, is_weaker: bool) {
	if !has_question(formula) do return formula, false // and nothing new is made, because even that can change how long Z3 takes
	if is_operation(formula, z3.OP_OR) { // many checks at once
		cases := arguments(formula)
		for &one in cases {
			is_one_weaker: bool
			one, is_one_weaker = with_solved_questions(one, keeps_questions)
			is_weaker ||= is_one_weaker
		}
		return z3.mk_or(z3_context, u32(len(cases)), raw_data(cases)), is_weaker
	}
	values: [dynamic]Term
	result, is_weaker = with_solutions(with_names_for_values(tidy(revealed(formula)), true, &values), &values, keeps_questions, 2)
	if is_weaker {
		g: Algebra
		result = and(with_named_products(&g, result), all_of(sizes_of_products(&g)))
	}
	return
}

with_solutions :: proc(formula: Term, values: ^[dynamic]Term, keeps_questions: bool, splits_left: int) -> (result: Term, is_weaker: bool) {
	MOST_VALUES :: 6
	formula := in_order(with_fewer_cases(with_known_conditions(formula), true))
	// What x if a else y is can only be said in both cases.
	if condition := condition_to_split(formula); condition != nil && splits_left > 0 {
		x, is_x_weaker := with_solutions(and(condition, formula), values, keeps_questions, splits_left - 1)
		y, is_y_weaker := with_solutions(and(not(condition), formula), values, keeps_questions, splits_left - 1)
		return or(x, y), is_x_weaker || is_y_weaker
	}
	result = formula
	// A forall around a question is needed for the same values.
	answers: map[Term]Term
	if len(values) > 0 do for part in subterms(result) do if is_about_numbers(part) && count_of(part) == 1 && has_question(body_of(part)) {
		says := true_formula
		for value in values[:min(len(values), MOST_VALUES)] do says = and(says, with_names_for_values(body_for(part, {value}), true, values))
		if !keeps_questions do answers[part] = says
		else do result = and(result, implies(part, says))
	}
	if len(answers) > 0 do result = with_answers(result, true, &answers)
	g: Algebra
	all := conjuncts(result)
	for equation in all do if is_operation(equation, z3.OP_EQ) && sort_in(argument(equation, 0)) == int_sort do add_equation(&g, argument(equation, 0), argument(equation, 1))
	add_quotients(&g)
	Question :: struct { question: Term, path: []Turn }
	Search :: struct { g: ^Algebra, path: [dynamic]Turn, questions: [dynamic]Question, count: int }
	look_at :: proc(s: ^Search, a: Term, is_true: bool) {
		look_at_parts :: proc(s: ^Search, parts: []Term, is_true, is_or: bool, is_first_false := false) {
			s.count += 1
			whole := s.count
			for part, i in parts {
				append(&s.path, Turn{whole, i, is_or})
				look_at(s, part, is_true != (is_first_false && i == 0))
				pop(&s.path)
			}
		}
		before, after, is_implication := implication(a)
		switch {
		case is_operation(a, z3.OP_NOT): look_at(s, argument(a, 0), !is_true)
		case is_operation(a, z3.OP_AND), is_operation(a, z3.OP_OR): look_at_parts(s, arguments(a), is_true, is_operation(a, z3.OP_OR) == is_true)
		case is_implication: look_at_parts(s, {before, after}, is_true, is_true, is_first_false = true)
		case is_true && is_operation(a, z3.OP_EQ) && sort_in(argument(a, 0)) == int_sort: add_equation(s.g, argument(a, 0), argument(a, 1), s.path[:])
		case is_question(a) && z3.is_quantifier_forall(z3_context, a) == is_true: append(&s.questions, Question{a, slice.clone(s.path[:])})
		}
	}
	search := Search{g = &g}
	names: Swaps
	for part in all do look_at(&search, part, true)
	add_quotients(&g)
	add_known_rests(&g, &all)
	// If an equation is in another case of an or, then the question isn't asked where it is true. The best ones are true wherever it is asked.
	is_useful_for :: proc(equation, question: []Turn, has_to_be_true: bool) -> bool {
		at := 0
		for at < min(len(equation), len(question)) && equation[at] == question[at] do at += 1
		if at < min(len(equation), len(question)) && equation[at].whole == question[at].whole && equation[at].is_or do return false
		if has_to_be_true do for step in equation[at:] do if step.is_or do return false
		return true
	}
	for asked in search.questions {
		question := asked.question
		is_forall := z3.is_quantifier_forall(z3_context, question)
		unknown := constants_for(question)
		body := body_for(question, unknown)
		equations: [dynamic]Term
		for part in subterms(body) do if is_operation(part, z3.OP_EQ) && sort_in(argument(part, 0)) == int_sort {
			for value in unknown do if contains(part, value) do add_once(&equations, part)
		}
		for equation in equations {
			may_use := make([]bool, len(g.equations))
			solutions: [][]Term
			facts: Term
			ok: bool
			for has_to_be_true in ([2]bool{true, false}) {
				for &may, i in may_use do may = is_useful_for(g.equations[i].path, asked.path, has_to_be_true)
				if solutions, facts, ok = solution_of(g, equation, unknown, may_use, &names); ok do break
			}
			if !ok do continue
			says := true_formula if is_forall else false_formula
			for values in solutions {
				one := body_for(question, values)
				says = and(says, one) if is_forall else or(says, one)
			}
			append(&all, facts)
			if len(equations) == 1 && !keeps_questions do answers[question] = says
			else do append(&all, implies(question, says) if is_forall else implies(says, question))
		}
	}
	for &part in all do part = swapped(with_answers(part, true, &answers), names)
	for name, i in names.to do append(&all, equal(name, names.from[i]))
	return all_of(all[:]), len(answers) > 0
}
