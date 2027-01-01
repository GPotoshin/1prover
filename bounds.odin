package main

import "core:slice"
import "core:strconv"
import "z3"

/*
What is calculated can overflow, and each time there is a case for that in the formula. Often something else in there says that the
numbers are small, so these cases are taken out before Z3 begins:

	0 <= a, a <= 1000, f(a + 1 if a + 1 <= max(int) else a + 1 - 1 << 64)		0 <= a, a <= 1000, f(a + 1)

The formulas that the bounds come from stay the same, so nothing gets lost.
*/

Bounds :: struct {
	known: map[Term]Interval,
	done: map[Term]Bounded,
	needed: [dynamic]Term,
	facts: map[Term]Term,
	differences: map[Term]Interval, // of n - m if 1 <= n - m is known, or m <= n - 1
	has_facts, has_differences, is_inside: bool,
	has_variables: map[Term]bool,
}

Bounded :: struct {
	ast: Term,
	using interval: Interval,
}

// With 'has_facts' also a condition is true or false if the formula says exactly that somewhere else.
with_fewer_cases :: proc(formula: Term, has_facts := false) -> Term {
	if is_operation(formula, z3.OP_OR) && !has_facts && has_case(formula) do return with_fewer_cases_in_all(formula)
	parts := conjuncts(formula)
	bounds := Bounds{has_facts = has_facts, has_differences = has_facts}
	is_source := make([]bool, len(parts))
	for _ in 0..<2 do for part, i in parts do if !has_case(part) do is_source[i] |= learn(&bounds, part)
	if has_facts do for part in parts {
		if is_operation(part, z3.OP_NOT) do bounds.facts[argument(part, 0)] = false_formula
		else do bounds.facts[part] = true_formula
	}
	result: [dynamic]Term
	for part, i in parts {
		one := part
		if is_source[i] && has_facts {
			is_opposite := is_operation(part, z3.OP_NOT)
			compared := argument(part, 0) if is_opposite else part
			// 0 <= rest, rest <= 1 and rest != 1: it is 0
			if is_opposite do for side in arguments(compared) do if known := bounds.known[side] or_else ANYTHING; known.low == known.high && !is_number(side) {
				append(&result, equal(side, big_number(known.low)))
			}
			one = apply(function_of(compared), bounded(&bounds, argument(compared, 0)).ast, bounded(&bounds, argument(compared, 1)).ast)
			if is_opposite do one = not(one)
		}
		if !is_source[i] do switch {
		case !has_facts || !is_application(part): one = bounded(&bounds, part).ast
		case is_operation(part, z3.OP_NOT) && is_application(argument(part, 0)): one = not(bounded_by_parts(&bounds, argument(part, 0)).ast)
		case: one = bounded_by_parts(&bounds, part).ast
		}
		if one == false_formula do return false_formula
		if one != true_formula do append(&result, one)
	}
	append(&result, ..bounds.needed[:])
	return all_of(result[:])
}

// A fact is shared only if it occurs in every alternative. The prefix
// length advances at most once per branch, even for (p && p) || q.
common_conjuncts :: proc(ways: []Term) -> (parts: [][]Term, common: [dynamic]Term) {
	parts = make([][]Term, len(ways))
	prefix: map[Term]int
	for way, i in ways {
		parts[i] = conjuncts(way)[:]
		for part in parts[i] do if prefix[part] == i do prefix[part] = i + 1
	}
	if len(parts) > 0 do for part in parts[0] do if prefix[part] == len(parts) do append(&common, part)
	return
}

// Several checks at once: bounds common to all alternatives apply throughout.
with_fewer_cases_in_all :: proc(formula: Term) -> (result: Term) {
	ways, common := common_conjuncts(arguments(formula))
	bounds: Bounds
	is_source: map[Term]bool
	for _ in 0..<2 do for part in common do if !has_case(part) && learn(&bounds, part) do is_source[part] = true
	result = false_formula
	for parts in ways {
		for &part in parts do if !is_source[part] do part = bounded(&bounds, part).ast
		result = or(result, all_of(parts))
	}
	return and(result, all_of(bounds.needed[:]))
}

/*
What a forall says first is known in the rest of it:

	forall i :: 0 <= i && i < n ==> p(i if i <= n else 0)		forall i :: 0 <= i && i < n ==> p(i)
*/
with_fewer_cases_inside :: proc(says: Term, outer: ^Bounds = nil) -> Term {
	if !has_case(says) do return says
	bounds := Bounds{has_differences = true, is_inside = true}
	if outer != nil {
		for term, interval in outer.known do bounds.known[term] = interval
		for term, interval in outer.differences do bounds.differences[term] = interval
	}
	all_with_fewer :: proc(bounds: ^Bounds, parts: []Term) -> []Term {
		is_source := make([]bool, len(parts))
		for _ in 0..<2 do for part, i in parts do if !has_case(part) do is_source[i] |= learn(bounds, part)
		for &part, i in parts do if !is_source[i] do part = bounded(bounds, part).ast
		return parts
	}
	result := true_formula
	switch function_kind(function_of(says)) {
	case z3.OP_AND:
		for part in arguments(says) do result = and(result, with_fewer_cases_inside(part, outer))
		return result
	case z3.OP_IMPLIES:
		for part in all_with_fewer(&bounds, conjuncts(argument(says, 0))[:]) do result = and(result, part)
		return implies(result, with_fewer_cases_inside(argument(says, 1), &bounds))
	case z3.OP_NOT:
		for part in all_with_fewer(&bounds, conjuncts(argument(says, 0))[:]) do result = and(result, part)
		return not(result)
	case z3.OP_OR:
		parts: [dynamic]Term
		flatten(says, true, &parts)
		result = false_formula
		for part in all_with_fewer(&bounds, parts[:]) do result = or(result, not(part))
		return result
	}
	return bounded(&bounds, says).ast
}

conjuncts :: proc(formula: Term) -> (parts: [dynamic]Term) {
	flatten(formula, false, &parts)
	return
}

// The checks of a group have a lot in common, so it is remembered.
has_case :: proc(formula: Term) -> (has_one: bool) {
	if !is_application(formula) do return false
	if known, is_known := has_cases[formula]; is_known do return known
	has_one = is_operation(formula, z3.OP_ITE)
	for i in 0..<argument_count(formula) do has_one ||= has_case(argument(formula, i))
	has_cases[formula] = has_one
	return
}
has_cases: map[Term]bool

flatten :: proc(formula: Term, is_opposite: bool, parts: ^[dynamic]Term) {
	kind := function_kind(function_of(formula)) if is_application(formula) else 0
	switch {
	case kind == z3.OP_NOT: flatten(argument(formula, 0), !is_opposite, parts)
	case kind == z3.OP_AND && !is_opposite, kind == z3.OP_OR && is_opposite:
		for part in arguments(formula) do flatten(part, is_opposite, parts)
	case kind == z3.OP_IMPLIES && (is_opposite || argument(formula, 0) == true_formula):
		if is_opposite do flatten(argument(formula, 0), false, parts)
		flatten(argument(formula, 1), is_opposite, parts)
	case: append(parts, not(formula) if is_opposite else formula)
	}
}

learn :: proc(bounds: ^Bounds, formula: Term) -> (ok: bool) {
	is_opposite := is_operation(formula, z3.OP_NOT)
	formula := argument(formula, 0) if is_opposite else formula
	low, high, distance := comparison(formula) or_return
	if is_opposite {
		if distance < 0 {
			a, b := low, high
			if ast_kind(a) == .NUMERAL_AST do a, b = b, a
			if ast_kind(b) != .NUMERAL_AST do return false
			known, number := bounds.known[a] or_else ANYTHING, interval_of_number(b)
			if known.low == number.low do known.low += 1
			else if known.high == number.high do known.high -= 1
			else do return false
			bounds.known[a] = known
			return true
		}
		low, high, distance = high, low, 1 - distance
	}
	shrink :: proc(bounds: ^Bounds, ast: Term, new: Interval) -> bool {
		before := bounds.known[ast] or_else ANYTHING
		both := Interval{max(before.low, new.low), min(before.high, new.high)}
		if ast_kind(ast) == .NUMERAL_AST || both == before || both.low > both.high do return false
		bounds.known[ast] = both
		return true
	}
	of :: proc(bounds: ^Bounds, ast: Term) -> Interval {
		if ast_kind(ast) == .NUMERAL_AST do return interval_of_number(ast)
		return bounds.known[ast] or_else ANYTHING
	}
	if bounds.has_differences && ast_kind(low) != .NUMERAL_AST && ast_kind(high) != .NUMERAL_AST {
		difference, number := difference_of(low, high)
		known := Interval{minus(distance, number), max(i128)} if distance >= 0 else {-number, -number}
		before := bounds.differences[difference] or_else ANYTHING
		both := Interval{max(before.low, known.low), min(before.high, known.high)}
		bounds.differences[difference] = both
		ok = both != before
	}
	x, y := of(bounds, low), of(bounds, high)
	if distance < 0 do return ok | shrink(bounds, low, y) | shrink(bounds, high, x)
	return ok | shrink(bounds, low, {min(i128), minus(y.high, distance)}) | shrink(bounds, high, {plus(x.low, distance), max(i128)})
}

difference_of :: proc(low, high: Term) -> (difference: Term, number: i128) {
	difference = in_order(sub(high, low))
	if is_operation(difference, z3.OP_ADD) do for part in arguments(difference) do if part := part; ast_kind(part) == .NUMERAL_AST {
		number = interval_of_number(part).low
		if number == min(i128) do return difference, 0
		return in_order(sub(difference, part)), number
	}
	return
}

known_difference :: proc(bounds: ^Bounds, low, high: Term) -> (between: Interval) {
	between = ANYTHING
	if sort_in(low) != int_sort do return // two keys of a map
	difference, number := difference_of(low, high)
	if is_number(difference) do between = interval_of_number(difference)
	if known, is_known := bounds.differences[difference]; is_known do between = {plus(known.low, number), plus(known.high, number)}
	difference, number = difference_of(high, low)
	if known, is_known := bounds.differences[difference]; is_known do between = {max(between.low, minus(-number, known.high)), min(between.high, minus(-number, known.low))}
	return
}

comparison :: proc(formula: Term) -> (low, high: Term, distance: i128, ok: bool) {
	if !is_application(formula) || argument_count(formula) != 2 do return
	a, b := argument(formula, 0), argument(formula, 1)
	if sort_in(a) != int_sort do return
	switch function_kind(function_of(formula)) {
	case z3.OP_LE: return a, b, 0, true
	case z3.OP_GE: return b, a, 0, true
	case z3.OP_LT: return a, b, 1, true
	case z3.OP_GT: return b, a, 1, true
	case z3.OP_EQ: return a, b, -1, true
	}
	return
}

interval_of_number :: proc(number: Term) -> Interval {
	n, ok := strconv.parse_i128(string(z3.get_numeral_string(z3_context, number)))
	return {n, n} if ok else ANYTHING
}

bounded :: proc(bounds: ^Bounds, ast: Term) -> (result: Bounded) {
	#partial switch ast_kind(ast) {
	case .NUMERAL_AST: return {ast, interval_of_number(ast) if sort_in(ast) == int_sort else ANYTHING}
	case .QUANTIFIER_AST: return {inside_of_forall(bounds, ast), ANYTHING}
	case .APP_AST:
	case: return {ast, ANYTHING}
	}
	if done, is_done := bounds.done[ast]; is_done do return done
	if fact := bounds.facts[ast]; fact != nil do return {fact, ANYTHING}
	result = bounded_by_parts(bounds, ast)
	known := bounds.known[ast] or_else ANYTHING
	result.interval = {max(result.low, known.low), min(result.high, known.high)}
	if always, is_known := verifier.intervals[ast]; is_known && !bounds.is_inside && !is_inside(result.interval, always) {
		result.interval = {max(result.low, always.low), min(result.high, always.high)}
		if !is_open(result.ast) do append(&bounds.needed, is_between(result.ast, always))
	}
	bounds.done[ast] = result
	return
}

bounded_by_parts :: proc(bounds: ^Bounds, ast: Term) -> (result: Bounded) {
	count, kind := argument_count(ast), function_kind(function_of(ast))
	if count == 0 do return {ast, ANYTHING}
	result.interval = ANYTHING
	if kind == z3.OP_ITE {
		condition := bounded(bounds, argument(ast, 0)).ast
		if condition == true_formula do return bounded(bounds, argument(ast, 1))
		if condition == false_formula do return bounded(bounds, argument(ast, 2))
		a, b := bounded(bounds, argument(ast, 1)), bounded(bounds, argument(ast, 2))
		if low, high, distance, is_comparison := comparison(argument(ast, 0)); is_comparison && distance >= 0 {
			x, y := bounded(bounds, low), bounded(bounds, high)
			if argument(ast, 1) == low do a.high = min(a.high, minus(y.high, distance))
			if argument(ast, 1) == high do a.low = max(a.low, plus(x.low, distance))
			if argument(ast, 2) == low do b.low = max(b.low, minus(y.low, distance - 1))
			if argument(ast, 2) == high do b.high = min(b.high, plus(x.high, distance - 1))
		}
		return {if_then_else(condition, a.ast, b.ast), union_of(a, b)}
	}
	args := make([]Term, count)
	parts := make([]Bounded, count)
	is_changed := false
	for &arg, i in args {
		parts[i] = bounded(bounds, argument(ast, i))
		arg = parts[i].ast
		is_changed ||= arg != argument(ast, i)
	}
	result.ast = apply(function_of(ast), ..args) if is_changed else ast
	switch kind {
	case z3.OP_NOT: result.ast = not(args[0])
	case z3.OP_IMPLIES: result.ast = implies(args[0], args[1])
	case z3.OP_AND, z3.OP_OR:
		if !slice.contains(args, true_formula) && !slice.contains(args, false_formula) do break
		result.ast = true_formula if kind == z3.OP_AND else false_formula
		for arg in args do result.ast = and(result.ast, arg) if kind == z3.OP_AND else or(result.ast, arg)
	case z3.OP_LE, z3.OP_GE, z3.OP_LT, z3.OP_GT, z3.OP_EQ:
		low, high, distance := comparison(ast) or_break
		x, y := bounded(bounds, low), bounded(bounds, high)
		if distance < 0 {
			if x.high < y.low || y.high < x.low do result.ast = false_formula
			else if x.low == x.high && x.interval == y.interval do result.ast = true_formula
		} else if x.high != max(i128) && plus(x.high, distance) <= y.low do result.ast = true_formula
		else if y.high != max(i128) && plus(x.low, distance) > y.high do result.ast = false_formula
		if result.ast != true_formula && result.ast != false_formula && len(bounds.differences) > 0 {
			between := known_difference(bounds, low, high)
			switch {
			case distance < 0 && (between.low > 0 || between.high < 0), distance >= 0 && between.high < distance: result.ast = false_formula
			case distance >= 0 && between.low >= distance, distance < 0 && between == {0, 0}: result.ast = true_formula
			}
		}
	case z3.OP_SELECT:
		// (a with x at i)[j] is x or a[j], if it's known that i = j, or that it isn't
		if !bounds.has_differences || count != 2 || is_open(ast) do break
		array := args[0]
		for is_operation(array, z3.OP_STORE) && argument_count(array) == 3 {
			between := known_difference(bounds, argument(array, 1), args[1])
			if between == {0, 0} do return bounded(bounds, argument(array, 2))
			if between.low <= 0 && between.high >= 0 do break
			array = argument(array, 0)
		}
		if array != args[0] do result.ast = element_at(array, args[1])
	case z3.OP_ADD:
		result.interval = {0, 0}
		for part in parts do result.interval = interval_sum(result.interval, part.interval)
	case z3.OP_SUB:
		result.interval = parts[0].interval
		for part in parts[1:] do result.interval = interval_difference(result.interval, part.interval)
	case z3.OP_MUL:
		result.interval = {1, 1}
		for part in parts do result.interval = product_of(result.interval, part.interval)
	case z3.OP_IDIV:
		if parts[0].low >= 0 && parts[1].low > 0 do result.interval = nonnegative_quotient(parts[0].interval, parts[1].interval)
	case z3.OP_MOD:
		// Z3's remainder for a negative dividend can be larger than its magnitude.
		if parts[1].low > 0 do result.interval = nonnegative_remainder(parts[0].interval if parts[0].low >= 0 else {0, max(i128)}, parts[1].interval)
	case z3.OP_UNINTERPRETED:
		if bounds.has_differences && count == 1 do for limited in verifier.limited_types do if function_of(ast) == encodings.limits[limited.type] && is_inside(parts[0].interval, limits_inside(limited.type)) do return parts[0]
	}
	return
}

inside_of_forall :: proc(bounds: ^Bounds, forall: Term) -> Term {
	Search :: struct { bounds: ^Bounds, using swaps: Swaps, seen: map[Term]bool }
	look_at :: proc(search: ^Search, ast: Term) {
		if search.seen[ast] do return
		search.seen[ast] = true
		if ast_kind(ast) == .QUANTIFIER_AST do look_at(search, body_of(ast))
		if !is_application(ast) do return
		if has_variables(search.bounds, ast) {
			for part in arguments(ast) do look_at(search, part)
		} else if new := bounded(search.bounds, ast).ast; new != ast do swap(search, ast, new)
	}
	search := Search{bounds = bounds}
	look_at(&search, body_of(forall))
	return swapped(forall, search)
}

has_variables :: proc(bounds: ^Bounds, ast: Term) -> (has: bool) {
	#partial switch ast_kind(ast) {
	case .NUMERAL_AST: return false
	case .APP_AST:
	case: return true
	}
	if known, is_known := bounds.has_variables[ast]; is_known do return known
	for part in arguments(ast) do if has_variables(bounds, part) {
		has = true
		break
	}
	bounds.has_variables[ast] = has
	return
}
