package main

import "core:fmt"
import "core:odin/tokenizer"
import "core:slice"
import "core:strings"
import "core:time"
import "z3"

/*
WHEN A FLOAT IS A NUMBER

In a proof a float is the number that it stands for, see reals.odin. That is right as long as none is NaN or infinite, and whether that is so
is asked after the proof: what comes from outside has to be finite because a clause says so, and what is calculated has to fit. If that can't
be shown then the result is only 'proved, if no float is NaN or infinite'.

A clause that is about what comes from outside has to be read as Odin does it, because !(x > 1) is true for a NaN. So here an infinity is a
number outside of the floats and NaN another one that isn't equal to itself, and what is calculated with one of them is unknown.
In a #Real clause every float is finite, so 'requires #Real(x >= 0)' is all that it takes. A Real(x) of what isn't a number is outside of the floats too.
*/
Floats :: struct {
	roundings: [dynamic]Rounding, // since the last keep_roundings()
	operands: map[Term][2]Term, // of what was calculated with floats: the two that the exact result is from
	to_ask: [dynamic]Float_Question,
	clause_uses: [dynamic]Clause_Use, // see defined.odin
	are_finite: [dynamic]Check,
	using in_clause: struct {
		claims, claims_here: Term, // the floats that it says are finite, and the ones in what is evaluated now
		is_claimed, is_required: bool, // it has to be true, and isn't only assumed
	},
	is_guarded: bool, // now everything means what it does in Odin
	is_nowhere_proved: bool, // so nobody else has asked whether what is calculated in the clause fits
	needs_ieee: bool,
	asks_about_nan: bool, // so 'if no float is NaN' would be no answer
	comes_from_nowhere: bool, // there is a float that nobody says anything about
}

// Whether something is a number is asked after the proof. Until then this is only written down, because all of the terms for it would be in the way.
Float_Question :: struct {
	path: Term,
	line: int,
	rounding: Rounding,
	what: string, // or it is about these values, and about what the clauses say of them
	values: []Value,
	clauses: []Clause,
	type: Clause_Type,
	scope: Scope,
	is_in_requires, is_for_callers: bool,
}

Rounding :: struct {
	x, y, exact: Term, // the first two are floats or nil
	bits: int,
}

is_inside_of_floats :: proc(a: Term, bits: int) -> Term {
	most := float_number(f64(max(f32)) if bits == 32 else max(f64))
	return and(real_at_most(negated(most), a), real_at_most(a, most))
}

// What is less than half a step above the largest float is rounded down to it.
fits_when_rounded :: proc(exact: Term, bits: int) -> Term {
	@(static, rodata) MOST := [?][2]int{{1 << 54 - 1, 970}, {1 << 25 - 1, 103}} // times a power of two
	most := MOST[1 if bits == 32 else 0]
	limit := real_number(doubled(u64(most[0]), most[1]))
	return and(real_less(negated(limit), exact), real_less(exact, limit))
}

note_rounding :: proc(x, y, exact: Term, bits: int) {
	if verifier.is_guarded || verifier.is_small do return
	append(&verifier.roundings, Rounding{x, y, exact, bits})
	if x != nil do verifier.operands[exact] = {x, y}
}

// Whatever a float was calculated from has been a number too, but not in a branch: that may be the one that wasn't taken.
all_inside_of_floats :: proc(path: ^Term, a: Term, bits: int, seen: ^map[Term]bool) {
	if a == nil || is_number(a) || seen[a] || len(seen) > 40 do return
	seen[a] = true
	path^ = and(path^, is_inside_of_floats(a, bits))
	term := real_term(a) or_else {}
	from := verifier.operands[a] or_else {}
	#partial switch term.function {
	case .Sum: from = {term.x, term.y} if term.ast != nil else from
	case .Nearest, .Scaled: from = verifier.operands[term.x] or_else {}
	case .Abs: from = {term.x, nil}
	}
	if is_operation(a, z3.OP_UMINUS) do from = {argument(a, 0), nil}
	for x in from do all_inside_of_floats(path, x, bits, seen)
}

// In a clause the variables of a quantifier are constants while it is evaluated, so what is shown for them is shown for all of their values.
keep_roundings :: proc(path: Term, line: int, is_wanted := true) {
	defer clear(&verifier.roundings)
	if verifier.defining != nil do verifier.comes_from_nowhere = true
	if !is_wanted || verifier.is_quiet || verifier.defining != nil do return
	for rounding in verifier.roundings do append(&verifier.to_ask, Float_Question{path = path if path != nil else true_formula, line = line, rounding = rounding})
}

keep_clause_roundings :: proc(scope: ^Scope, line: int) {
	is_definition := scope.pred != nil && scope.outer == nil // for any parameters
	if is_definition do verifier.comes_from_nowhere = true
	keep_roundings(scope.known, line, (verifier.is_claimed || verifier.is_nowhere_proved) && !is_definition)
}

has_to_be_finite :: proc(path, condition: Term, line: int, what: string, rounding := Rounding{}) {
	if condition == true_formula || rounding.exact != nil && is_small_enough(path, rounding) do return
	for check in verifier.are_finite do if check.path == path && check.condition == condition do return
	append(&verifier.are_finite, Check{path = path, condition = condition, line = line, goal = {kind = .Finite, clause = what}})
}

has_floats :: proc(type: ^Type, outer: ^Enclosing_Type = nil) -> bool {
	if type.kind == .Real do return is_float(type)
	for parent := outer; parent != nil; parent = parent.outer do if parent.type == type do return false
	here := Enclosing_Type{type, outer}
	if type.record != nil do for field in type.record.fields do if has_floats(field.type, &here) do return true
	return type.element != nil && has_floats(type.element, &here)
}

// All floats in it, if that can be said without following pointers
all_finite :: proc(value: Value) -> (condition: Term, ok: bool) {
	condition = true_formula
	if value.type == nil || !has_floats(value.type) do return condition, true
	#partial switch value.kind {
	case .Real:
		if ieee_float(value.type) do return ieee_test("fp_is_finite", value).ast, true
		return is_inside_of_floats(value.ast, value.length), true
	case .Record:
		for field in fields_of(value) do condition = and(condition, all_finite(field) or_return)
		return condition, true
	case .Slice, .Array:
		k := fresh_constant("k", int_sort)
		element := element_at(value.ast, k)
		inside := all_finite({type = value.type.element, ast = element}) or_return
		length := value.len if value.kind == .Slice else int_const(i64(value.length))
		return for_all({k}, {pattern(element)}, implies(and(at_most(int_const(0), k), less(k, length)), inside)), true
	}
	return
}

// What is known about these values is what the clauses say, and that as Odin reads them.
come_from_outside :: proc(what: string, values: []Value, clauses: []Clause, type: Clause_Type, scope: ^Scope, line: int, is_for_callers := false) {
	if verifier.is_ieee || verifier.is_small do return
	found: [dynamic]Value
	for value in values do if value.type != nil && has_floats(value.type) do append(&found, value)
	if len(found) == 0 do return
	note_floats()
	scope := scope^
	scope.env = slice.clone(scope.env) // the variables go on changing
	append(&verifier.to_ask, Float_Question{line = line, what = strings.clone(what), values = found[:], clauses = clauses, type = type, scope = scope, is_for_callers = is_for_callers})
}

ask :: proc(question: ^Float_Question, requires: Term) {
	path := and(requires, question.path) if question.is_in_requires else question.path
	if rounding := question.rounding; rounding.exact != nil {
		seen: map[Term]bool
		for x in ([2]Term{rounding.x, rounding.y}) do all_inside_of_floats(&path, x, rounding.bits, &seen)
		has_to_be_finite(path, fits_when_rounded(rounding.exact, rounding.bits), question.line, "what is calculated here may be too large for a float", rounding)
		return
	}
	path = requires if question.is_for_callers else what_odin_reads(question.clauses, question.type, &question.scope)
	if question.scope.known != nil do path = and(question.scope.known, path)
	for value in question.values {
		condition, ok := all_finite(value)
		if ok do has_to_be_finite(path, condition, question.line, fmt.tprintf("no clause says that %s is finite, as in 'requires #Real(x >= 0)'", question.what))
		else do verifier.comes_from_nowhere = true
	}
}

what_odin_reads :: proc(clauses: []Clause, type: Clause_Type, scope: ^Scope) -> Term {
	be_quiet()
	verifier.is_guarded = true
	defer verifier.is_guarded = false
	calculations, applied := len(verifier.calculations), len(verifier.applied)
	defer {
		resize(&verifier.calculations, calculations)
		resize(&verifier.applied, applied)
	}
	facts := verifier.clause_has_facts
	defer verifier.clause_has_facts = facts
	all := real_less(float_number(max(f64)), not_a_number())
	for binding in scope.env do if binding.ghost_type == nil && binding.value.type != nil do all = and(all, type_invariant(binding.value)) // of the parameters
	if scope.result != nil do all = and(all, type_invariant(scope.result^))
	for clause in clauses do if clause.type == type && !clause.is_off && !says_disjoint(clause) {
		if condition, ok := evaluate_clause(clause, scope); ok do all = and(all, condition)
	}
	return all
}

// Something is proved for any type, but x == x is wrong for a NaN.
known_for_numbers :: proc(type: ^Type) { if verifier.is_ieee && has_floats(type) do verifier.theorem.has_floats, verifier.comes_from_nowhere = true, true }

not_a_number :: proc() -> Term { return z3.mk_const(z3_context, symbol("nan!"), real_sort) }
is_nan :: proc(a: Term) -> Term { return false_formula if is_number(a) else or(equal(a, not_a_number()), equal(a, negated(not_a_number()))) }

// A #Real around a proposition also says that every float in there is finite. For what is only assumed, it is enough that each comparison
// says so for its own ones. That is also right for the variables of a quantifier.
evaluate_with_claims :: proc(node: ^Ast_Node, scope: ^Scope, is_whole: bool) -> (value: Value, ok: bool) {
	claims, here := verifier.claims, verifier.claims_here
	if is_whole do verifier.claims = true_formula
	verifier.claims_here = true_formula
	value = evaluate_as_written(node, scope) or_return
	if .Real in node.traversal_flags && is_float_value(value) do claim_finite(node, value, scope) or_return
	if value.type != nil && value.kind == .Bool {
		if verifier.is_guarded do value.ast = and(value.ast, verifier.claims_here)
		if is_whole do value.ast = and(value.ast, verifier.claims)
	} else if !is_whole do here = and(here, verifier.claims_here)
	verifier.claims_here = here
	if is_whole do verifier.claims = claims
	return value, true
}

claim_finite :: proc(node: ^Ast_Node, value: Value, scope: ^Scope) -> (ok: bool) {
	condition, is_known := all_finite(value)
	if !is_known do return true
	if verifier.is_guarded do verifier.claims_here = and(verifier.claims_here, condition)
	for around := scope; around != nil; around = around.outer do if len(around.bound) > 0 do return verifier.is_guarded || clause_error(node, ABOUT_REALS)
	if verifier.claims == nil do return clause_error(node, ABOUT_REALS)
	verifier.claims = and(verifier.claims, condition if scope.known == nil else implies(scope.known, condition))
	return true
}

unknown_float :: proc(name: string, type: ^Type, arguments: ..Term) -> Term {
	return apply(function(fmt.tprintf("%s%d!unknown", name, type.length), sorts_of(arguments), real_sort), ..arguments)
}

// The same with the rules of Odin for what isn't a number
guarded :: proc(op: tokenizer.Token_Kind, x, y, value: Value, exact: Term = nil) -> Value {
	if !verifier.is_guarded || !is_float(x.type) do return value
	value := value
	if value.kind == .Bool {
		either_nan := or(is_nan(x.ast), is_nan(y.ast))
		value.ast = or(either_nan, value.ast) if op == .Not_Eq else and(not(either_nan), value.ast)
		return value
	}
	fits := and(is_inside_of_floats(x.ast, x.length), and(is_inside_of_floats(y.ast, y.length), fits_when_rounded(exact, value.length)))
	value.ast = if_then_else(fits, value.ast, unknown_float(tokenizer.tokens[op], value.type, x.ast, y.ast))
	return value
}

guarded_conversion :: proc(converted: Value, exact: Term) -> Value {
	if !verifier.is_guarded do return converted
	converted := converted
	converted.ast = if_then_else(fits_when_rounded(exact, converted.length), converted.ast, unknown_float("rounded", converted.type, exact))
	return converted
}

prove_finite :: proc(work: ^time.Duration) {
	theorem := verifier.theorem
	if !theorem.has_floats || verifier.comes_from_nowhere || len(verifier.roundings) > 0 do return
	before := verifier.checks
	defer verifier.checks = before
	requires: Term = true_formula
	for &question in verifier.to_ask do if question.is_for_callers {
		requires = what_odin_reads(question.clauses, .Requires, &question.scope)
		break
	}
	positions: [2][dynamic]int // what is calculated here, and what the callers give
	for &question in verifier.to_ask {
		before := len(verifier.are_finite)
		ask(&question, requires)
		for i in before..<len(verifier.are_finite) do append(&positions[int(question.is_for_callers)], i)
	}
	if verifier.comes_from_nowhere do return
	verifier.checks = verifier.are_finite
	states := make([]Check_State, len(verifier.checks))
	are_all_proved :: proc(states: []Check_State, positions: []int, work: ^time.Duration) -> bool {
		if len(positions) > 0 do decide(states, positions, .Note, work)
		for i in positions do if .Proved not_in states[i].flags {
			if options.checks do detail("%s: %s", place(verifier.checks[i].line), verifier.checks[i].goal.clause)
			return false
		}
		for i in positions do use_lemmas_of(states[i])
		return true
	}
	theorem.is_up_to_callers = are_all_proved(states, positions[0][:], work) // then whoever is proved without the note only gives it numbers
	theorem.has_floats = !theorem.is_up_to_callers || !are_all_proved(states, positions[1][:], work)
}

// The requires can't be used for what is calculated in themselves, as long as nobody knows that it fits.
begin_with_floats :: proc(env: []Binding, clauses: []Clause, scope: ^Scope, line: int) {
	for &question in verifier.to_ask do question.is_in_requires = true
	for binding in env do come_from_outside(fmt.tprintf("'%s'", binding.name), {binding.value}, clauses, .Requires, scope, line, is_for_callers = true)
}

test_of_number :: proc(name: string, x: Value) -> Value {
	note_floats()
	verifier.asks_about_nan ||= verifier.is_claimed && !verifier.is_required
	if name == "fp_is_negative_zero" do verifier.needs_ieee = true // a number has only one zero
	if !verifier.is_guarded do return bool_value(true_formula if name == "fp_is_finite" else false_formula)
	inside := is_inside_of_floats(x.ast, x.length)
	return bool_value(inside if name == "fp_is_finite" else is_nan(x.ast) if name == "fp_is_nan" else and(not(inside), not(is_nan(x.ast))))
}

// Most often the limits in the clauses are far away from what is too large for a float: abs(x) <= 100. Then nobody has to ask Z3.
is_small_enough :: proc(path: Term, rounding: Rounding) -> bool {
	largest := f64(max(f32)) if rounding.bits == 32 else max(f64)
	limits := limits_in(path, largest)
	for x in ([2]Term{rounding.x, rounding.y}) do if x != nil do limits.known[x] = most_of_float(&limits, x)
	return most_of(&limits, rounding.exact) < largest * 0.99
}

UNLIMITED :: max(f64) * 2

Limits :: struct {
	low, high, known: map[Term]f64,
	largest: f64, // float
}

limits_in :: proc(path: Term, largest: f64) -> (limits: Limits) {
	find_limits :: proc(limits: ^Limits, a: Term, left: ^int) {
		if left^ -= 1; left^ < 0 || !is_application(a) do return
		kind := function_kind(function_of(a))
		if kind == z3.OP_AND do for part in arguments(a) do find_limits(limits, part, left)
		if kind != z3.OP_LE && kind != z3.OP_LT && kind != z3.OP_EQ do return
		x, y := argument(a, 0), argument(a, 1)
		if sort_in(x) != real_sort do return
		limit(limits, x, y)
		if kind == z3.OP_EQ do limit(limits, y, x)
	}
	limit :: proc(limits: ^Limits, x, y: Term) { // x <= y
		high := size_of_number(y) if is_number(y) else limits.high[y] or_else UNLIMITED
		low := -size_of_number(x) if is_number(x) else limits.low[x] or_else -UNLIMITED
		if term, is_real := real_term(x); is_real && term.function == .Abs {
			limits.high[term.x] = min(high, limits.high[term.x] or_else UNLIMITED)
			limits.low[term.x] = max(-high, limits.low[term.x] or_else -UNLIMITED)
		}
		if !is_number(x) do limits.high[x] = min(high, limits.high[x] or_else UNLIMITED)
		if !is_number(y) do limits.low[y] = max(low, limits.low[y] or_else -UNLIMITED)
	}
	limits.largest = largest
	for _ in 0..<3 { // 0 <= c && c <= b && b <= 100
		left := 2000
		find_limits(&limits, path, &left)
	}
	return
}

size_of_number :: proc(a: Term) -> f64 { return abs(z3.get_numeral_double(z3_context, a)) * (1 + 1e-15) + 1e-300 }

// None is larger than this. All calculations with it are rounded too, and the factors are more than what that can lose.
most_of :: proc(limits: ^Limits, a: Term) -> (most: f64) {
	if known, is_known := limits.known[a]; is_known do return known
	defer limits.known[a] = most
	if is_number(a) do return size_of_number(a)
	if limit := max(limits.high[a] or_else UNLIMITED, -(limits.low[a] or_else -UNLIMITED)); limit < UNLIMITED do return limit
	most = UNLIMITED
	if !is_application(a) do return
	if term, is_real := real_term(a); is_real {
		#partial switch term.function {
		case .Sum: return (most_of_float(limits, term.x) + most_of_float(limits, term.y)) * (1 + 1e-6) + 1e-30
		case .Nearest, .Scaled: return most_of(limits, term.x) * (1 + 1e-6) + 1e-30
		case .Abs: return most_of(limits, term.x)
		}
		return
	}
	switch function_kind(function_of(a)) {
	case z3.OP_ADD, z3.OP_SUB, z3.OP_UMINUS:
		most = 0
		for part in arguments(a) do most += most_of(limits, part) * (1 + 1e-6)
	case z3.OP_MUL:
		most = 1
		for part in arguments(a) do most *= max(most_of(limits, part), 1e-300) * (1 + 1e-6)
	case z3.OP_ITE: return max(most_of(limits, argument(a, 1)), most_of(limits, argument(a, 2)))
	}
	return
}

most_of_float :: proc(limits: ^Limits, a: Term) -> f64 { return min(limits.largest, most_of(limits, a)) } // any other real can be larger
