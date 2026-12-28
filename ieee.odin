package main

import "core:odin/tokenizer"
import "z3"

// Only typed Odin floats use FP sorts. Real and untyped decimal literals
// remain rationals. A conversion to a machine type rounds once at its width.
ieee_float :: proc(type: ^Type) -> bool { return options.ieee && type != nil && is_float(type) }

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

ieee_predicate :: proc(name: string) -> bool {
	return name == "fp_is_nan" || name == "fp_is_inf" || name == "fp_is_finite" || name == "fp_is_negative_zero"
}

ieee_test :: proc(name: string, a: Term) -> Value {
	c := z3_context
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
