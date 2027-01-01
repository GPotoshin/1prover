package main

import "core:math"
import "core:odin/tokenizer"
import "z3"

// Only typed Odin floats use FP sorts. Real and untyped decimal literals
// remain rationals. A conversion to a machine type rounds once at its width.
ieee_float :: proc(type: ^Type) -> bool { return verifier.is_ieee && type != nil && is_float(type) }

ieee_rounding :: proc() -> Term { return z3.mk_fpa_round_nearest_ties_to_even(z3_context) }

// These facts hold for every input, independently of the current path.
// Avoid bit-blasting a divider merely to prove a result equals itself.
IEEE_Class :: struct {
	nan: Term, // exact NaN condition, nil if unknown
	finite, nonzero: bool, // sufficient facts only
}

ieee_nan :: proc(a: Term) -> Term {
	if condition := verifier.ieee_classes[a].nan; condition != nil do return condition
	return z3.mk_fpa_is_nan(z3_context, a)
}

ieee_constant :: proc(a: Term, type: ^Type) -> Value {
	x := simplified(z3.mk_fpa_to_fp_real(z3_context, ieee_rounding(), a, sort_of(type)))
	if x not_in verifier.ieee_classes {
		finite := is_true(not(or(z3.mk_fpa_is_nan(z3_context, x), z3.mk_fpa_is_infinite(z3_context, x))))
		verifier.ieee_classes[x] = {false_formula, finite, finite && is_true(not(z3.mk_fpa_is_zero(z3_context, x)))}
	}
	return {type = type, ast = x}
}

// Conversion from a machine integer must preserve signedness and width,
// including on a verification pass where Z3 represents that integer as Int.
ieee_conversion :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if !ieee_float(type) do return // no total FP -> Real or FP -> int conversion
	sort := sort_of(type)
	rm := ieee_rounding()
	if ieee_float(value.type) do return {type = type, ast = z3.mk_fpa_to_fp_float(z3_context, rm, value.ast, sort)}, true
	if value.unbounded || value.kind != .Int && value.kind != .Sized do return
	width := 64 if value.kind == .Int else value.length
	word := value.ast if is_bits(value.type) else z3.mk_int2bv(z3_context, u32(width), value.ast)
	converted.type = type
	if value.kind == .Int || value.is_signed do converted.ast = z3.mk_fpa_to_fp_signed(z3_context, rm, word, sort)
	else do converted.ast = z3.mk_fpa_to_fp_unsigned(z3_context, rm, word, sort)
	verifier.ieee_classes[converted.ast] = {nan = false_formula, finite = width <= 64 || type.length == 64}
	return converted, true
}

// Z3's structural equality distinguishes the zeros and identifies NaNs.
// Odin comparisons use fp.eq and ordered relations, even for x == x.
ieee_binary :: proc(op: tokenizer.Token_Kind, x, y: Value) -> (value: Value, ok: bool) {
	a, b := x.ast, y.ast
	c := z3_context
	if a == b do #partial switch op {
	case .Cmp_Eq, .Lt_Eq, .Gt_Eq: return bool_value(not(ieee_nan(a))), true
	case .Not_Eq: return bool_value(ieee_nan(a)), true
	case .Lt, .Gt: return bool_value(false_formula), true
	case .Quo:
		// x/x is exactly one for every finite nonzero x, even a subnormal.
		invalid := or(ieee_nan(a), or(z3.mk_fpa_is_zero(c, a), z3.mk_fpa_is_infinite(c, a)))
		one := ieee_constant(real_one(), x.type)
		return {type = x.type, ast = if_then_else(invalid, z3.mk_fpa_nan(c, sort_of(x.type)), one.ast)}, true
	}
	#partial switch op {
	case .Cmp_Eq: return bool_value(z3.mk_fpa_eq(c, a, b)), true
	case .Not_Eq: return bool_value(not(z3.mk_fpa_eq(c, a, b))), true
	case .Lt:     return bool_value(z3.mk_fpa_lt(c, a, b)), true
	case .Lt_Eq:  return bool_value(z3.mk_fpa_leq(c, a, b)), true
	case .Gt:     return bool_value(z3.mk_fpa_lt(c, b, a)), true
	case .Gt_Eq:  return bool_value(z3.mk_fpa_leq(c, b, a)), true
	case .Add: value.ast = z3.mk_fpa_add(c, ieee_rounding(), a, b)
	case .Sub: value.ast = z3.mk_fpa_sub(c, ieee_rounding(), a, b)
	case .Mul: value.ast = z3.mk_fpa_mul(c, ieee_rounding(), a, b)
	case .Quo: value.ast = z3.mk_fpa_div(c, ieee_rounding(), a, b)
	case: return
	}
	value.type = x.type
	left, right := verifier.ieee_classes[a], verifier.ieee_classes[b]
	// Adding a finite operand cannot cancel an infinity. Scaling by
	// a finite nonzero operand may overflow but cannot introduce NaN.
	if op == .Add || op == .Sub {
		if left.finite do verifier.ieee_classes[value.ast] = {nan = ieee_nan(b)}
		else if right.finite do verifier.ieee_classes[value.ast] = {nan = ieee_nan(a)}
	} else if right.nonzero do verifier.ieee_classes[value.ast] = {nan = ieee_nan(a)}
	else if op == .Mul && left.nonzero do verifier.ieee_classes[value.ast] = {nan = ieee_nan(b)}
	return value, true
}

// x <= 0.1 in a #Real: 0.1 is no float, so this is about the one below it. What is calculated there isn't a float at all.
ieee_exactly :: proc(op: tokenizer.Token_Kind, left, right: Value) -> (value: Value, ok: bool) {
	op, x, y := op, left, right
	if op < .Cmp_Eq || op > .Gt_Eq do return
	if !is_float_value(x) {
		x, y = y, x
		op = .Gt if op == .Lt else .Gt_Eq if op == .Lt_Eq else .Lt if op == .Gt else .Lt_Eq if op == .Gt_Eq else op
	}
	if is_float_value(y) {
		if x.length < y.length do x = ieee_conversion(x, y.type) or_return
		if y.length < x.length do y = ieee_conversion(y, x.type) or_return
		return ieee_binary(op, x, y)
	}
	if y.type == nil || y.kind != .Real && y.kind != .Int || !is_number(y.ast) do return
	exact := y.ast if y.kind == .Real else int_to_real(y.ast)
	near := nearest_float(exact, x.length) or_return
	if float_number(near) != exact {
		if op == .Cmp_Eq || op == .Not_Eq do return bool_value(false_formula if op == .Cmp_Eq else true_formula), true
		is_upper := op == .Lt || op == .Lt_Eq // then the largest float below it is the limit, and otherwise the smallest one above it
		if is_true(real_less(exact, float_number(near))) == is_upper {
			towards := min(f64) if is_upper else max(f64)
			near = f64(math.nextafter(f32(near), f32(towards))) if x.length == 32 else math.nextafter(near, towards)
		}
		op = .Lt_Eq if is_upper else .Gt_Eq
	}
	return ieee_binary(op, x, ieee_constant(float_number(near), x.type))
}

ieee_predicate :: proc(name: string) -> bool {
	return name == "fp_is_nan" || name == "fp_is_inf" || name == "fp_is_finite" || name == "fp_is_negative_zero"
}

ieee_test :: proc(name: string, x: Value) -> Value {
	c, a := z3_context, x.ast
	switch name {
	case "fp_is_nan": return bool_value(ieee_nan(a))
	case "fp_is_inf": return bool_value(z3.mk_fpa_is_infinite(c, a))
	case "fp_is_finite": return bool_value(not(or(z3.mk_fpa_is_nan(c, a), z3.mk_fpa_is_infinite(c, a))))
	case "fp_is_negative_zero": return bool_value(and(z3.mk_fpa_is_zero(c, a), z3.mk_fpa_is_negative(c, a)))
	}
	unreachable()
}

print_ieee :: proc(a: Term, bits: int) {
	if is_true(z3.mk_fpa_is_nan(z3_context, a)) { log("NaN"); return }
	if is_true(z3.mk_fpa_is_infinite(z3_context, a)) {
		log("-Inf" if is_true(z3.mk_fpa_is_negative(z3_context, a)) else "+Inf")
		return
	}
	word: u64
	if z3.get_numeral_uint64(z3_context, simplified(z3.mk_fpa_to_ieee_bv(z3_context, a)), &word) {
		if bits == 32 do log("%v", transmute(f32)u32(word))
		else do log("%v", transmute(f64)word)
	} else do log("%s", string(z3.ast_to_string(z3_context, a)))
}

/*
Every proof is tried with numbers first, see reals.odin, because that is much faster. If it only holds without NaN and infinity, or doesn't work at
all, then it is tried once more with the bits. Whatever that proves is true for every float, and if it doesn't work the first result stays.
*/
MILLISECONDS_WITH_BITS :: 10_000
MILLISECONDS_WITHOUT_NOTE :: 2_000 // it is proved already, but only for numbers

limit_try_with_bits :: proc(before: ^Theorem_Result) {
	if before == nil do return
	is_proved := before.state == .Proved
	most: u32 = MILLISECONDS_WITHOUT_NOTE if is_proved else MILLISECONDS_WITH_BITS
	options.budget = min(options.budget, most) if options.budget != 0 else most
	if is_proved do without_examples = true // they are only there to say what is wrong
}

try_with_bits :: proc(job: ^Theorem_Job) -> (again: bool) {
	theorem, result := job.theorem, &job.result
	if !theorem.is_ieee {
		is_worth_it := result.needs_ieee || result.has_floats && !result.is_wrong && (result.state == .Proved || (job.kind == .Whole || job.kind == .Second_Try) && result.state != .Proved)
		if !is_worth_it do return false
		if !result.needs_ieee do theorem.with_numbers = new_clone(result^)
		theorem.is_ieee = true
		return true
	}
	if theorem.with_numbers == nil do return false
	before := theorem.with_numbers^
	theorem.with_numbers = nil
	before.time += result.time
	if result.state == .Proved || result.state == .Not_Proved && result.is_wrong && before.state != .Proved {
		result.time = before.time
		return false
	}
	result^ = before
	theorem.is_ieee, theorem.has_bits = false, false
	return false
}
