package main

import "core:fmt"
import "core:math"
import "core:odin/tokenizer"
import "core:slice"
import "core:strings"
import "z3"

/*
A Real only exists in clauses, and whatever is calculated with one is exact. A float is the number that it stands for. With two of them
Odin takes the nearest float to the exact result, and how far away that can be is all that is known about it:

	x + y                   for x, y: f64 the nearest one, like in the code
	#Real(x + y)            exact
	#Real(f64(x + y))       rounded once

There is no infinity and no NaN here: x == x is proved, and wrong for a NaN. So a proof is about floats that are numbers, and whether they are is
another question, see finite.odin. What isn't proved here, and what asks for a NaN or the sign of a zero, is tried with the bits, see ieee.odin.
exp, ln, log2, sqrt and cos in a clause are the exact ones.
*/

real_sort: ^z3.Sort

type_real, type_f16, type_f32, type_f64, type_written: ^Type // the last one is a number like 0.5, it takes the type of whatever it is used with

Reals :: struct {
	ieee_classes: map[Term]IEEE_Class,
	has_reals, has_crash, is_ieee: bool,
	real_functions: [Real_Function][len(FLOATS)]^z3.Func_Decl,
	using floats: Floats,
}

WRITTEN :: -1

// The digits and the exponent are in binary. The smallest float above 0 is twice 2^-half_of_smallest, and the exact ones begin at 0 in real_functions.
Float_Format :: struct { bits, digits, exponent_bits, half_of_smallest: int }
@(rodata) FLOATS := [3]Float_Format{{64, 53, 11, 1075}, {32, 24, 8, 150}, {16, 11, 5, 25}}

float_index :: proc(bits: int) -> int { return 1 if bits == 32 else 2 if bits == 16 else 0 }
float_format :: proc(bits: int) -> Float_Format { return FLOATS[float_index(bits)] }
largest_float :: proc(bits: int) -> f64 { return f64(max(f32)) if bits == 32 else f64(max(f16)) if bits == 16 else max(f64) }
in_format :: proc(x: f64, bits: int) -> f64 { return f64(f32(x)) if bits == 32 else f64(f16(x)) if bits == 16 else x }

next_float :: proc(x: f64, bits: int, is_up: bool) -> f64 {
	towards := math.INF_F64 if is_up else -math.INF_F64
	return f64(math.nextafter(f32(x), f32(towards))) if bits == 32 else f64(math.nextafter(f16(x), f16(towards))) if bits == 16 else math.nextafter(x, towards)
}

has_even_digits :: proc(x: f64, bits: int) -> bool {
	return (u64(transmute(u32)f32(x)) if bits == 32 else u64(transmute(u16)f16(x)) if bits == 16 else transmute(u64)x) & 1 == 0
}

is_float :: proc(type: ^Type) -> bool { return type.kind == .Real && type.length > 0 }

note_floats :: proc() { if !verifier.is_ieee && verifier.defining == nil && verifier.theorem != nil do verifier.theorem.has_floats = true }

Real_Function :: enum {
	Sum, // the nearest float to x + y, for two floats
	Nearest,
	Scaled, // of a float times a power of two, that is exact if it isn't tiny
	Of_Int,
	Abs,
	Exp,
	Ln,
	Log2,
	Sqrt,
	Cos,
	Truncated, // int(x) if it doesn't fit
	Error, // how far a rounded number is from the exact one, at most
}

FIRST_EXACT :: Real_Function.Abs

@(rodata) FUNCTION_NAMES := [Real_Function]string{.Sum = "sum", .Nearest = "nearest", .Scaled = "scaled", .Of_Int = "of_int", .Abs = "abs", .Exp = "exp", .Ln = "ln", .Log2 = "log2", .Sqrt = "sqrt", .Cos = "cos", .Truncated = "truncated", .Error = "error"}

Real_Term :: struct {
	function: Real_Function,
	bits: int,
	ast, x, y: Term,
}

doubled :: proc(n: u64, times: int) -> string {
	digits: [dynamic]byte
	for n := n; n > 0 || len(digits) == 0; n /= 10 do append(&digits, byte(n % 10))
	for _ in 0..<times {
		carry: byte
		for &digit in digits {
			carry += 2 * digit
			digit, carry = carry % 10, carry / 10
		}
		if carry > 0 do append(&digits, carry)
	}
	slice.reverse(digits[:])
	for &digit in digits do digit += '0'
	return string(digits[:])
}

real_number :: proc(text: string) -> Term { return z3.mk_numeral(z3_context, fmt.ctprint(text), real_sort) }
one_half_to_the :: proc(n: int) -> Term { return real_number(fmt.tprintf("1/%s", doubled(1, n))) }
is_number :: proc(a: Term) -> bool { return ast_kind(a) == .NUMERAL_AST }
is_true :: proc(a: Term) -> bool { return simplified(a) == true_formula }
real_zero :: proc() -> Term { return real_number("0") }
real_one :: proc() -> Term { return real_number("1") }

float_number :: proc(x: f64) -> Term {
	bits := transmute(u64)x
	exponent := int(bits >> 52 & 0x7ff)
	n := bits & (1 << 52 - 1)
	if exponent > 0 do n |= 1 << 52
	else do exponent = 1
	exponent -= 1075
	sign := "-" if bits >> 63 == 1 else ""
	if exponent >= 0 do return real_number(fmt.tprintf("%s%s", sign, doubled(n, exponent)))
	return real_number(fmt.tprintf("%s%d/%s", sign, n, doubled(1, -exponent)))
}

nearest_float :: proc(a: Term, bits: int) -> (x: f64, ok: bool) {
	if !is_number(a) do return
	x = in_format(z3.get_numeral_double(z3_context, a), bits)
	if math.is_nan(x) || math.is_inf(x) do return
	others := [2]f64{next_float(x, bits, true), next_float(x, bits, false)}
	distance :: proc(a: Term, x: f64) -> Term {
		difference := simplified(sub(a, float_number(x)))
		return difference if is_true(at_most(real_zero(), difference)) else simplified(sub(real_zero(), difference))
	}
	for other in others do if !math.is_inf(other) {
		mine, its := distance(a, x), distance(a, other)
		if is_true(less(its, mine)) || its == mine && has_even_digits(other, bits) do x = other
	}
	return x, true
}

float_value :: proc(x: f64, type: ^Type) -> Value { return {type = type, ast = float_number(x)} }

// 1.0e3 and 1e-3 are floats, but Odin says that 1e3 is an int.
float_literal :: proc(text: string) -> (value: Value, ok: bool) {
	text, _ := strings.remove_all(text, "_")
	exponent := 0
	is_whole := !strings.contains_rune(text, '.')
	if at := strings.index_any(text, "eE"); at >= 0 {
		exponent = parse_whole(text[at+1:]) or_return
		text = text[:at]
	}
	if strings.has_prefix(text, "0h") || abs(exponent) > 400 do return
	is_whole &&= exponent >= 0
	whole, fraction := text, ""
	if at := strings.index_byte(text, '.'); at >= 0 do whole, fraction = text[:at], text[at+1:]
	exponent -= len(fraction)
	digits := fmt.tprintf("%s%s", whole, fraction)
	for digit in digits do if digit < '0' || digit > '9' do return
	if digits == "" do return
	zeros := strings.repeat("0", abs(exponent))
	if is_whole do return untyped(z3.mk_numeral(z3_context, fmt.ctprintf("%s%s", digits, zeros), int_sort)), true
	return {type = type_written, ast = real_number(fmt.tprintf("%s%s", digits, zeros) if exponent >= 0 else fmt.tprintf("%s/1%s", digits, zeros))}, true
}

parse_whole :: proc(text: string) -> (n: int, ok: bool) {
	is_negative := strings.has_prefix(text, "-")
	for digit in text[1 if is_negative || strings.has_prefix(text, "+") else 0:] {
		if digit < '0' || digit > '9' || n > 10000 do return
		n = 10 * n + int(digit - '0')
	}
	return -n if is_negative else n, text != ""
}

int_to_real :: proc(a: Term) -> Term { if is_number(a) do return real_number(string(z3.get_numeral_string(z3_context, a))); return z3.mk_int2real(z3_context, a) }

as_in_code :: proc(value: Value) -> Value { x, ok := nearest_float(value.ast, 64); return float_value(x, type_written) if ok else {} }

written_result :: proc(op: tokenizer.Token_Kind, left, right: Value) -> Value {
	x, x_ok := to_real(left, type_f64)
	y, y_ok := to_real(right, type_f64)
	if !x_ok || !y_ok || left.kind == .Real && left.type != type_written || right.kind == .Real && right.type != type_written do return {}
	value, ok := calculate_reals(op, x, y)
	if ok && value.kind == .Real {
		if ieee_float(value.type) {
			// A folded expression must still be a finite untyped literal.
			a := simplified(z3.mk_fpa_to_real(z3_context, value.ast))
			if !is_number(a) do return {}
			value.negative_zero = a == real_zero() && is_true(z3.mk_fpa_is_negative(z3_context, value.ast))
			value.ast = a
		}
		value.type = type_written
	}
	return value if ok else {}
}

to_real :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if value.type == type do return value, true
	a: Term
	#partial switch value.kind {
	case .Real:
		if ieee_float(value.type) do return
		if type.length > 0 && value.length != WRITTEN || type.length == WRITTEN do return
		a = value.ast
	case .Int, .Sized:
		if is_bits(value.type) do return
		if type.length > 0 && !is_number(value.ast) do return
		if quotient, is_one := value.special.(^Ast_Node); is_one {
			up, down := text_of_node(first(quotient)), text_of_node(last(quotient))
			ok = clause_error(quotient, "a real number is needed here, and '%s/%s' is the integer without the rest. Write '%s.0/%s'", up, down, up, down)
			if !verifier.is_quiet do verifier.said_why = quotient
			return
		}
		a = int_to_real(value.ast)
	case: return
	}
	if type.length > 0 {
		if ieee_float(type) {
			converted = ieee_constant(a, type)
			if value.negative_zero do converted.ast = z3.mk_fpa_neg(z3_context, converted.ast)
			return converted, true
		}
		x := nearest_float(a, type.length) or_return
		return float_value(x, type), true
	}
	return {type = type, ast = a}, true
}

same_reals :: proc(left, right: Value) -> (x, y: Value, ok: bool) {
	if left.type == right.type do return left, right, true
	if left.kind != .Real && right.kind != .Real do return
	type := type_real
	if left.type != type_real && right.type != type_real {
		if is_float(left.type) do type = left.type
		if is_float(right.type) do type = right.type
		if type == type_real && is_number(left.ast) && is_number(right.ast) do type = type_written // 1.0 / (1 << 53)
	}
	x = to_real(left, type) or_return
	y = to_real(right, type) or_return
	return x, y, true
}

compared :: proc(op: tokenizer.Token_Kind, a, b: Term, less, at_most: proc(a, b: Term) -> Term) -> Term {
	#partial switch op {
	case .Cmp_Eq: return equal(a, b)
	case .Not_Eq: return not(equal(a, b))
	case .Lt:     return less(a, b)
	case .Lt_Eq:  return at_most(a, b)
	case .Gt:     return less(b, a)
	case .Gt_Eq:  return at_most(b, a)
	}
	return nil
}

calculate_reals :: proc(op: tokenizer.Token_Kind, left, right: Value) -> (value: Value, ok: bool) {
	x, y, are_same := same_reals(left, right)
	if !are_same {
		if op < .Cmp_Eq || op > .Gt_Eq do return
		x = to_real(left, type_real) or_return
		y = to_real(right, type_real) or_return
	}
	if ieee_float(x.type) do return ieee_binary(op, x, y)
	a, b := x.ast, y.ast
	if is_float(x.type) do note_floats()
	if formula := compared(op, a, b, real_less, real_at_most); formula != nil do return guarded(op, x, y, bool_value(formula)), true
	if op != .Add && op != .Sub && op != .Mul && op != .Quo do return
	zero := real_zero()
	if op == .Quo && b == zero do return
	if is_number(a) && is_number(b) {
		if !is_float(x.type) do return {type = x.type, ast = simplified(exact_result(op, a, b))}, true
		m, n := nearest_float(a, x.length) or_return, nearest_float(b, x.length) or_return
		result: f64
		#partial switch op {
		case .Add: result = m + n
		case .Sub: result = m - n
		case .Mul: result = m * n
		case .Quo: result = m / n
		}
		result = in_format(result, x.length) // an f64 has so many digits that it can be rounded twice
		if math.is_nan(result) || math.is_inf(result) do return
		return float_value(result, x.type), true
	}
	if !is_float(x.type) do return {type = x.type, ast = exact_result(op, a, b)}, true
	value.type = x.type
	exact := exact_result(op, a, b)
	if a != zero && b != zero do note_rounding(a, b, exact, x.length)
	#partial switch op {
	case .Add, .Sub:
		if op == .Sub do b = negated(b)
		if a == zero do value.ast = b
		else if b == zero do value.ast = a
		else if a == b do value.ast = exact_result(.Add, a, b)
		else {
			if z3.get_ast_id(z3_context, a) > z3.get_ast_id(z3_context, b) do a, b = b, a
			value.ast = apply(real_function(.Sum, x.length), a, b)
		}
	case .Mul, .Quo:
		if op == .Mul && is_number(a) do a, b = b, a
		if power, is_power := power_of_two(b); is_power {
			if op == .Quo do power = -power
			value.ast = exact if power >= 0 else apply(real_function(.Scaled, x.length), exact)
		} else do value.ast = apply(real_function(.Nearest, x.length), exact)
	}
	return guarded(op, x, y, value, exact), true
}

power_of_two :: proc(a: Term) -> (n: int, ok: bool) {
	x := nearest_float(a, 64) or_return
	if x == 0 || float_number(x) != a do return
	fraction, exponent := math.frexp(x)
	return exponent - 1, abs(fraction) == 0.5
}

exact_result :: proc(op: tokenizer.Token_Kind, a, b: Term) -> Term {
	#partial switch op {
	case .Add: return add(a, b)
	case .Sub: return sub(a, b)
	case .Mul: return multiply(b, a) if is_number(b) else multiply(a, b)
	case .Quo:
		if is_number(b) do return multiply(simplified(z3.mk_div(z3_context, real_one(), b)), a)
		return z3.mk_div(z3_context, a, b)
	}
	panic("this isn't one of the four")
}

negated :: proc(a: Term) -> Term { return simplified(z3.mk_unary_minus(z3_context, a)) if is_number(a) else z3.mk_unary_minus(z3_context, a) }

real_at_most :: proc(a, b: Term) -> Term { formula := z3.mk_le(z3_context, a, b); return simplified(formula) if is_number(a) && is_number(b) else formula }

real_less :: proc(a, b: Term) -> Term { formula := z3.mk_lt(z3_context, a, b); return simplified(formula) if is_number(a) && is_number(b) else formula }

convert_real :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if value.type == type do return value, true
	if type.kind == .Real {
		if converted, ok = to_real(value, type); ok do return
		if ieee_float(value.type) || ieee_float(type) do return ieee_conversion(value, type)
		if value.kind == .Sized && is_bits(value.type) do return
		#partial switch value.kind {
		case .Int, .Sized:
			limits := interval_of(value)
			most := i128(1) << uint(float_format(type.length).digits)
			if -most <= limits.low && limits.high <= most do return {type = type, ast = int_to_real(value.ast)}, true
			if value.unbounded || value.length == 128 && type.length == 32 || type.length == 16 do note_rounding(nil, nil, int_to_real(value.ast), type.length)
			return guarded_conversion({type = type, ast = apply(real_function(.Of_Int, type.length), value.ast)}, int_to_real(value.ast)), true
		case .Real:
			if 0 < value.length && value.length < type.length do return {type = type, ast = value.ast}, true // an exact one has no length
			if is_number(value.ast) do if x, fits := nearest_float(value.ast, type.length); fits do return float_value(x, type), true
			note_rounding(nil, nil, value.ast, type.length)
			return guarded_conversion({type = type, ast = apply(real_function(.Nearest, type.length), value.ast)}, value.ast), true
		}
		return
	}
	if ieee_float(value.type) || type.kind != .Int && type.kind != .Sized || is_bits(type) || value.kind != .Real do return
	is_negative := real_less(value.ast, real_zero())
	down :: proc(a: Term) -> Term { return z3.mk_real2int(z3_context, a) }
	whole := if_then_else(is_negative, sub(int_const(0), down(negated(value.ast))), down(value.ast))
	limits := limits_of(type)
	other := apply(real_function(.Truncated), value.ast)
	converted = {type = type, ast = if_then_else(is_between(whole, limits), whole, if_then_else(is_between(other, limits), other, int_const(0)))}
	return converted, true
}

built_in_of_reals :: proc(name: string, arguments: []Value) -> (value: Value, known, ok: bool) {
	switch name {
	case "min", "max":
		value = arguments[0]
		for other in arguments[1:] {
			x, y, are_same := same_reals(value, other)
			if !are_same || ieee_float(x.type) do return {}, true, false
			value = x
			is_less := real_less(y.ast, x.ast)
			value.ast = if_then_else(is_less, x.ast, y.ast) if name == "max" else if_then_else(is_less, y.ast, x.ast)
			value = guarded(.Mod, x, y, value, value.ast)
		}
		return value, true, true
	case "abs":
		if len(arguments) != 1 do return
		value = arguments[0]
		if ieee_float(value.type) do value.ast = z3.mk_fpa_abs(z3_context, value.ast)
		else if is_number(value.ast) do value.ast = value.ast if is_true(real_at_most(real_zero(), value.ast)) else negated(value.ast)
		else do value.ast = apply(real_function(.Abs), value.ast)
		return value, true, true
	}
	return
}

exact_function_named :: proc(name: string) -> (function: Real_Function, is_known: bool) {
	for function in Real_Function.Exp..=Real_Function.Cos do if FUNCTION_NAMES[function] == name do return function, true
	return
}

is_exact_function :: proc(name: string) -> (is_known: bool) { _, is_known = exact_function_named(name); return }

exact_function :: proc(name: string, arguments: []Value) -> (value: Value, known, ok: bool) {
	function := exact_function_named(name) or_return
	if len(arguments) != 1 do return
	x, is_real := to_real(arguments[0], type_real)
	if !is_real do return {}, true, false
	return {type = type_real, ast = apply(real_function(function), x.ast)}, true, true
}

real_function :: proc(which: Real_Function, bits := 0) -> ^z3.Func_Decl {
	// A procedure with only integer parameters may still round its result.
	// In that case no parameter has requested a Real sort yet.
	verifier.has_reals = true
	known := &verifier.real_functions[which][float_index(bits)]
	if known^ == nil {
		name := fmt.tprintf("%s!", FUNCTION_NAMES[which]) if bits == 0 else fmt.tprintf("%s%d!", FUNCTION_NAMES[which], bits)
		argument := int_sort if which == .Of_Int else real_sort
		known^ = function(name, {argument, argument} if which == .Sum || which == .Error else {argument}, int_sort if which == .Truncated else real_sort)
	}
	return known^
}

real_term :: proc(a: Term) -> (term: Real_Term, ok: bool) {
	if !is_application(a) do return
	declaration := function_of(a)
	for functions, function in verifier.real_functions do for other, i in functions do if other == declaration {
		term = {function, 0 if function >= FIRST_EXACT else FLOATS[i].bits, a, argument(a, 0), nil}
		if function == .Sum || function == .Error do term.y = argument(a, 1)
		return term, true
	}
	return
}

is_near :: proc(a, b, distance: Term) -> Term { return and(real_at_most(sub(a, b), distance), real_at_most(sub(b, a), distance)) }

is_from_to :: proc(x, a, b: Term) -> Term {
	is_upwards := is_true(real_at_most(a, b))
	return and(real_at_most(a, x), real_at_most(x, b)) if is_upwards else and(real_at_most(b, x), real_at_most(x, a))
}

has_products :: proc(a: Term) -> bool { for part in subterms(a) do if is_operation(part, z3.OP_MUL) && len(factors_of(part)) > 1 do return true; return false }

// What is true for this one alone. 'more' is what only some proofs need, and 'lines' are straight ones near exp, ln and log2.
facts_of_real :: proc(term: Real_Term) -> (basic, more, lines: Term) {
	more, lines = true_formula, true_formula
	zero, one := real_zero(), real_one()
	t, x := term.ast, term.x
	format := float_format(term.bits)
	epsilon := real_number(fmt.tprintf("1/%d", 1 << uint(format.digits) + 1))
	tiny := tiny_number(format.half_of_smallest)
	is_at_most_size :: proc(error, x: Term) -> Term { return or(real_at_most(error, x), real_at_most(error, negated(x))) }
	rounded :: proc(t, exact, relative, absolute: Term) -> Term {
		// Different exact results can round to the same t. An error bound
		// for t alone would let an exact addition force both errors to zero.
		zero, error := real_zero(), apply(real_function(.Error), t, exact)
		all := is_near(t, exact, error)
		if relative == nil do all = and(all, real_at_most(error, absolute))
		else if absolute == nil do return and(all, is_at_most_size(error, multiply(relative, exact)))
		else do all = and(all, is_at_most_size(sub(error, absolute), multiply(relative, exact)))
		return and(all, and(implies(real_at_most(zero, exact), real_at_most(zero, t)), implies(real_at_most(exact, zero), real_at_most(t, zero))))
	}
	switch term.function {
	case .Sum:
		exact := add(x, term.y)
		basic = rounded(t, exact, epsilon, nil) // a sum is never too small for a float
		error := apply(real_function(.Error), t, exact)
		// Sterbenz: x - y has no error if neither of them is more than twice as big as the other one.
		is_near :: proc(x, y: Term) -> Term {
			opposite := negated(y)
			return and(real_at_most(opposite, add(x, x)), real_at_most(x, add(opposite, opposite)))
		}
		is_difference := is_operation(term.y, z3.OP_UMINUS) || is_operation(term.y, z3.OP_MUL) && is_number(argument(term.y, 0)) && is_true(real_less(argument(term.y, 0), zero))
		if is_difference && !is_number(x) do more = implies(or(is_near(x, term.y), is_near(term.y, x)), equal(t, exact))
		return and(basic, and(is_at_most_size(error, x), is_at_most_size(error, term.y))), more, lines
	case .Nearest: return rounded(t, x, epsilon, tiny), more, lines
	case .Scaled:
		is_large := or(real_at_most(one_half_to_the(100), x), real_at_most(x, negated(one_half_to_the(100))))
		return and(rounded(t, x, nil, tiny), implies(is_large, equal(t, x))), more, lines
	case .Of_Int:
		exact := int_to_real(x)
		most := i128(1) << uint(format.digits)
		return and(rounded(t, exact, epsilon, nil), implies(is_between(x, {-most, most}), equal(t, exact))), more, lines
	case .Abs: return and(and(and(real_at_most(x, t), real_at_most(negated(x), t)), real_at_most(zero, t)), or(equal(t, x), equal(t, negated(x)))), more, lines
	case .Exp:
		more = and(implies(real_less(x, zero), real_less(t, one)), real_at_most(add(one, x), t))
		if !has_products(x) do more = and(more, real_at_most(multiply(t, sub(one, x)), one))
		// straight lines above it: exp(x) <= 1 + x * slope for x between 0 and end
		for line in ([][2]string{{"1", "1.7183"}, {"1/1024", "1025/1024"}, {"-1", "0.6321"}, {"-1/1024", "1023/1024"}}) {
			end, slope := real_number(line[0]), real_number(line[1])
			lines = and(lines, implies(is_from_to(x, zero, end), real_at_most(t, add(one, multiply(slope, x)))))
		}
		return real_less(zero, t), more, lines
	case .Ln, .Log2:
		y := sub(x, one)
		scale := one if term.function == .Ln else real_number("1.4427")
		all := and(go_together(one, x, zero, t), implies(real_at_most(one, x), real_at_most(t, multiply(scale, y))))
		if term.function == .Log2 do all = and(all, equal_if(x, real_number("2"), t, one))
		else {
			all = and(all, real_at_most(t, y))
			if !has_products(x) do all = and(all, real_at_most(y, multiply(t, x)))
		}
		for line in ([][2]string{{"-1/2", "1.3863"}, {"-1/1024", "1025/1024"}, {"1", "0.6931"}, {"1/1024", "1023/1024"}}) {
			end, slope := real_number(line[0]), real_number(line[1])
			// log2(1 + y) is ln(1 + y) / ln(2), and 1.4427 is too much where that makes it greater
			if term.function == .Log2 do slope = multiply(slope, scale if line[0][0] == '-' else real_number("1.4426"))
			lines = and(lines, implies(is_from_to(y, zero, end), real_at_most(multiply(slope, y), t)))
		}
		return more, implies(real_less(zero, x), all), lines
	case .Sqrt: return implies(real_at_most(zero, x), and(real_at_most(zero, t), equal(multiply(t, t), x))), more, lines
	case .Cos:
		// 1 - x^2/2 <= cos(x) <= 1 - x^2/2 + x^4/24, for every x
		square := multiply(x, x)
		near := sub(one, multiply(square, real_number("0.5")))
		all := and(real_at_most(near, t), real_at_most(multiply(real_number("24"), t), add(multiply(real_number("24"), near), multiply(square, square))))
		return and(all, and(real_at_most(real_number("-1"), t), real_at_most(t, one))), more, lines
	case .Truncated, .Error:
	}
	return true_formula, more, lines
}

go_together :: proc(x, y, a, b: Term) -> Term { return and(z3.mk_iff(z3_context, real_at_most(x, y), real_at_most(a, b)), z3.mk_iff(z3_context, real_at_most(y, x), real_at_most(b, a))) }
equal_if :: proc(a, b, x, y: Term) -> Term { return implies(equal(a, b), equal(x, y)) }

// All of the roundings in a formula like (x + y) * z together: what it is without them, how large the difference is at most, and how large
// that is at most (also with them, if the error is added).
Exact :: struct {
	value, error, size: Term,
	is_exact: bool,
}

exact_value_of :: proc(known: ^map[Term]Exact, a: Term) -> (result: Exact) {
	if result, is_known := known[a]; is_known do return result
	defer known[a] = result
	rounded :: proc(before: Exact, bits: int, has_smallest: bool) -> Exact {
		format := float_format(bits)
		error := add(before.error, multiply(real_number(fmt.tprintf("1/%d", 1 << uint(format.digits))), add(before.size, before.error)))
		return {before.value, add(error, tiny_number(format.half_of_smallest)) if has_smallest else error, before.size, false}
	}
	sum :: proc(a, b: Exact) -> Exact { return {add(a.value, b.value), add(a.error, b.error), add(a.size, b.size), a.is_exact && b.is_exact} }
	product :: proc(a, b: Exact) -> Exact {
		error := add(add(multiply(a.error, b.size), multiply(a.size, b.error)), multiply(a.error, b.error))
		return {multiply(a.value, b.value), error, multiply(a.size, b.size), a.is_exact && b.is_exact}
	}
	if term, is_term := real_term(a); is_term do #partial switch term.function {
	case .Sum:     return rounded(sum(exact_value_of(known, term.x), exact_value_of(known, term.y)), term.bits, false)
	case .Nearest: return rounded(exact_value_of(known, term.x), term.bits, true)
	case .Scaled:
		before := exact_value_of(known, term.x)
		return {before.value, add(before.error, tiny_number(float_format(term.bits).half_of_smallest)), before.size, false}
	}
	zero := real_zero()
	if is_number(a) do return {a, zero, simplified(if_then_else(real_at_most(zero, a), a, negated(a))), true}
	kind := function_kind(function_of(a)) if is_application(a) else 0
	if kind == z3.OP_ADD || kind == z3.OP_MUL {
		result = exact_value_of(known, argument(a, 0))
		for i in 1..<argument_count(a) {
			other := exact_value_of(known, argument(a, i))
			result = sum(result, other) if kind == z3.OP_ADD else product(result, other)
		}
		return result
	}
	if kind == z3.OP_SUB || kind == z3.OP_UMINUS {
		minus_one := exact_value_of(known, real_number("-1"))
		if kind == z3.OP_UMINUS do return product(minus_one, exact_value_of(known, argument(a, 0)))
		return sum(exact_value_of(known, argument(a, 0)), product(minus_one, exact_value_of(known, argument(a, 1))))
	}
	return {a, zero, apply(real_function(.Abs), a), true}
}

facts_of_roundings :: proc(terms: []Real_Term, facts: ^[dynamic]Term) {
	known: map[Term]Exact
	for term in terms do if term.function == .Sum || term.function == .Nearest || term.function == .Scaled {
		is_first := exact_value_of(&known, term.x).is_exact && (term.y == nil || exact_value_of(&known, term.y).is_exact)
		exact := exact_value_of(&known, term.ast)
		if is_first do continue
		most := add(exact.size, exact.error)
		append(facts, is_near(term.ast, exact.value, exact.error), and(real_at_most(term.ast, most), real_at_most(negated(term.ast), most)))
	}
}

facts_of_two_reals :: proc(s, t: Real_Term) -> Term {
	zero := real_zero()
	if s.function == .Exp && t.function == .Ln do return implies(real_less(zero, t.x), go_together(s.x, t.ast, s.ast, t.x))
	if s.bits != t.bits do return true_formula
	if s.function == .Sum && t.function == .Nearest || s.function == .Nearest && t.function == .Sum { // x + y and f64(x + y) in a #Real
		sum, other := s if s.function == .Sum else t, s if s.function == .Nearest else t
		return equal(s.ast, t.ast) if (is_operation(other.x, z3.OP_ADD) || is_operation(other.x, z3.OP_SUB)) && simplified(sub(add(sum.x, sum.y), other.x)) == zero else true_formula
	}
	if s.function != t.function do return true_formula
	#partial switch s.function {
	case .Exp: return go_together(s.x, t.x, s.ast, t.ast)
	case .Ln, .Log2: return implies(and(real_less(zero, s.x), real_less(zero, t.x)), go_together(s.x, t.x, s.ast, t.ast))
	case .Sqrt: return implies(and(real_at_most(zero, s.x), real_at_most(zero, t.x)), go_together(s.x, t.x, s.ast, t.ast))
	case .Cos: return equal_if(s.x, negated(t.x), s.ast, t.ast)
	}
	return true_formula
}

// exp(x) * exp(y) = exp(x + y) and ln(x) + ln(y) = ln(x * y), also for what is only smaller or greater
facts_of_three_reals :: proc(x, y, z: Real_Term) -> Term {
	go_along :: proc(x, y, a, b: Term) -> Term { return and(implies(real_at_most(x, y), real_at_most(a, b)), implies(real_at_most(y, x), real_at_most(b, a))) }
	if x.function == .Exp do return go_along(add(x.x, y.x), z.x, multiply(x.ast, y.ast), z.ast)
	zero := real_zero()
	are_positive := and(and(real_less(zero, x.x), real_less(zero, y.x)), real_less(zero, z.x))
	return implies(are_positive, go_along(multiply(x.x, y.x), z.x, add(x.ast, y.ast), z.ast))
}

// 1/2^n, by a name, or Z3 would calculate with hundreds of digits all the time
tiny_number :: proc(n: int) -> Term { return z3.mk_const(z3_context, symbol(fmt.tprintf("tiny%d!", n)), real_sort) }
fact_of_tiny_number :: proc(n: int) -> Term { return and(real_less(real_zero(), tiny_number(n)), real_at_most(tiny_number(n), one_half_to_the(n))) }

MOST_OF_THREE :: 6

// The floats between 64 and 128 are all equally far from each other. So below 128 the error is at most half of that, and 100 * epsilon is more.
error_below_a_power :: proc(term: Real_Term, most: f64) -> Term {
	if !(most < 1e30) || most < 1e-30 do return nil
	exact := add(term.x, term.y) if term.function == .Sum else term.x
	exponent := int(math.ceil(math.log2(most * (1 - 1e-5))))
	power :: proc(n: int) -> Term { return real_number(doubled(1, n)) if n >= 0 else one_half_to_the(-n) }
	is_below := and(real_at_most(negated(power(exponent)), exact), real_at_most(exact, power(exponent)))
	return implies(is_below, real_at_most(apply(real_function(.Error), term.ast, exact), power(exponent - float_format(term.bits).digits - 1)))
}

// If the exact result isn't above 1 then the nearest float isn't either, because 1 is one.
stays_on_its_side :: proc(term: Real_Term, number: Term) -> Term {
	if x, ok := nearest_float(number, term.bits); !ok || float_number(x) != number do return true_formula
	exact := add(term.x, term.y) if term.function == .Sum else term.x
	return and(implies(real_at_most(exact, number), real_at_most(term.ast, number)), implies(real_at_most(number, exact), real_at_most(number, term.ast)))
}

MOST_NUMBERS :: 8

facts_about_reals :: proc(formula: Term) -> []Term {
	alone, together, lines := facts_of_reals_in(formula)
	return slice.concatenate([][]Term{alone, together, lines})
}

// If x is at most a bit greater than y, then so is exp(x) relative to exp(y).
lines_of_two_reals :: proc(s, t: Real_Term) -> Term {
	all := true_formula
	if s.function != .Exp || t.function != .Exp do return all
	for pair in ([][2]Real_Term{{s, t}, {t, s}}) do for bits := 10; bits <= 50; bits += 5 {
		a, b, small := pair[0], pair[1], one_half_to_the(bits)
		factor := add(add(real_one(), small), multiply(small, small))
		all = and(all, implies(real_at_most(sub(a.x, b.x), small), real_at_most(a.ast, multiply(factor, b.ast))))
	}
	return all
}

facts_of_reals_in :: proc(formula: Term, only_ground := false, has_more := true) -> (alone, together, lines: []Term) {
	Search :: struct {
		terms: [dynamic]Real_Term,
		numbers: [dynamic]Term, // that something is compared with
		seen: map[Term]bool,
		with_variable: [Real_Function][len(FLOATS)]bool,
	}
	find :: proc(search: ^Search, a: Term) -> (has_variable: bool) {
		if known, is_known := search.seen[a]; is_known do return known
		#partial switch ast_kind(a) {
		case .VAR_AST: return true
		case .QUANTIFIER_AST:
			search.seen[a] = true
			find(search, body_of(a))
			return true
		case .APP_AST:
			for part in arguments(a) do if find(search, part) do has_variable = true
			search.seen[a] = has_variable
			kind := function_kind(function_of(a))
			if kind == z3.OP_LE || kind == z3.OP_LT do for part in arguments(a) do if is_number(part) && sort_in(part) == real_sort && part != real_zero() do add_once(&search.numbers, part)
			term, is_real := real_term(a)
			if !is_real do return
			if has_variable do search.with_variable[term.function][float_index(term.bits)] = true
			else do append(&search.terms, term)
		}
		return
	}
	facts, others, straight: [dynamic]Term
	if !verifier.has_reals do return
	search: Search
	for definition in verifier.definitions_of_preds do find(&search, definition)
	find(&search, formula)
	for format, i in FLOATS {
		is_there := search.with_variable[.Nearest][i] || search.with_variable[.Scaled][i]
		for term in search.terms do is_there ||= (term.function == .Nearest || term.function == .Scaled) && float_index(term.bits) == i
		if is_there do append(&facts, fact_of_tiny_number(format.half_of_smallest))
	}
	limits := limits_in(formula, max(f64))
	is_about_functions := false // with exp in it there is enough to think about
	for term in search.terms do is_about_functions ||= term.function == .Exp || term.function == .Ln || term.function == .Log2
	of_function: [Real_Function][dynamic]Real_Term
	for term in search.terms {
		basic, more, lines := facts_of_real(term)
		if basic != true_formula do append(&facts, basic)
		if more != true_formula && has_more do append(&facts, more)
		if has_more && !is_about_functions && (term.function == .Sum || term.function == .Nearest) {
			if fact := error_below_a_power(term, most_of(&limits, term.ast)); fact != nil do append(&facts, fact)
			if len(search.numbers) <= MOST_NUMBERS do for number in search.numbers do append(&facts, stays_on_its_side(term, number))
		}
		if lines != true_formula do append(&straight, lines)
		append(&of_function[term.function], term)
	}
	facts_of_roundings(search.terms[:], &facts)
	for s, i in search.terms do for t, j in search.terms do if i < j || s.function == .Exp && t.function == .Ln {
		if fact := facts_of_two_reals(s, t); fact != true_formula do append(&others, fact)
		if fact := lines_of_two_reals(s, t); i < j && fact != true_formula do append(&straight, fact)
	}
	for function in ([]Real_Function{.Exp, .Ln, .Log2}) do if terms := of_function[function][:]; len(terms) <= MOST_OF_THREE {
		for x, i in terms do for y in terms[i:] do for z in terms do if z != x && z != y do append(&others, facts_of_three_reals(x, y, z))
	}
	if !only_ground do for widths, function in search.with_variable do for is_there, i in widths do if is_there {
		declaration := real_function(function, 0 if function >= FIRST_EXACT else FLOATS[i].bits)
		variable :: proc(declaration: ^z3.Func_Decl, function: Real_Function, bits: int) -> Real_Term {
			term := Real_Term{function = function, bits = bits, x = fresh_constant("x", int_sort if function == .Of_Int else real_sort)}
			if function == .Sum || function == .Error {
				term.y = fresh_constant("y", real_sort)
				term.ast = apply(declaration, term.x, term.y)
			} else do term.ast = apply(declaration, term.x)
			return term
		}
		bits := 0 if function >= FIRST_EXACT else FLOATS[i].bits
		s, t := variable(declaration, function, bits), variable(declaration, function, bits)
		basic, more, lines := facts_of_real(s)
		for fact in ([]Term{basic, more, lines}) do if fact != true_formula do append(&facts, for_all({s.x, s.y} if s.y != nil else {s.x}, {pattern(s.ast)}, fact))
		if both := facts_of_two_reals(s, t); both != true_formula do append(&others, for_all({s.x, t.x}, {pattern(s.ast, t.ast)}, both))
	}
	return facts[:], others[:], straight[:]
}

print_real :: proc(model: ^z3.Model, value: Value) {
	a := value_in(model, value.ast)
	if ieee_float(value.type) { print_ieee(a, value.length); return }
	if x, is_known := nearest_float(a, max(value.length, 16) if value.length > 0 else 64); is_known {
		if value.length == 16 do log("%v", f16(x))
		else if value.length == 32 do log("%v", f32(x))
		else do log("%v", x)
	} else do log("%s", string(z3.get_numeral_decimal_string(z3_context, a, 10)))
}
