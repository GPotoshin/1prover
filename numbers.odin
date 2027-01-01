package main

import "base:intrinsics"
import "core:fmt"
import "core:odin/tokenizer"
import "z3"

/*
Numbers are unbounded for Z3, so each operation has to say what is left if the result doesn't fit in the type. That is hard for Z3,
and most of the time it can't happen. So it is known for every number between which two it always is, and only if the result of
these can be too big there is something about that in the formula.
*/

Interval :: struct {
	low, high: i128,
}

ANYTHING :: Interval{min(i128), max(i128)}

limits_of :: proc(type: ^Type) -> Interval {
	if type.kind == .Int do switch type.range {
	case .Int:  return {i128(min(i64)), i128(max(i64))}
	case .Nat, .Stored_Nat: return {0, max(i128)}
	case .Length: return {0, SMALL_LENGTH if verifier.is_small else MOST_ELEMENTS}
	case .Zahl: return ANYTHING
	}
	if type.kind == .Bool do return {0, 1}
	if type.kind != .Sized || type.length <= 0 || type.length > 128 do return ANYTHING
	// The high endpoint denotes infinity for a u128. Its actual maximum is a bit vector.
	if type.length == 128 do return {min(i128) if type.is_signed else 0, max(i128)}
	if type.is_signed do return {-1 << uint(type.length - 1), 1 << uint(type.length - 1) - 1}
	return {0, 1 << uint(type.length) - 1}
}

// All of these are in the type. For a T that nobody knows that is less than what limits_of() says, and only this tells if nothing overflows.
limits_inside :: proc(type: ^Type) -> Interval { return {0, 127} if is_unknown_number(type) else limits_of(type) }

plus :: proc(x, y: i128) -> i128 {
	if x == min(i128) || y == min(i128) do return min(i128)
	if x == max(i128) || y == max(i128) do return max(i128)
	sum, too_big := intrinsics.overflow_add(x, y)
	return sum if !too_big else max(i128) if x > 0 else min(i128)
}

minus :: proc(x, y: i128) -> i128 { return plus(x, max(i128) if y == min(i128) else min(i128) if y == max(i128) else -y) }

// Only a lower min or an upper max means infinity. The opposite
// endpoint may equal that same machine integer and still be finite.
// On overflow widen the affected side, preserving the other bound.
interval_sum :: proc(x, y: Interval) -> Interval {
	lo, lo_wrap := intrinsics.overflow_add(x.low, y.low)
	hi, hi_wrap := intrinsics.overflow_add(x.high, y.high)
	if lo_wrap || x.low == min(i128) || y.low == min(i128) do lo = min(i128)
	if hi_wrap || x.high == max(i128) || y.high == max(i128) do hi = max(i128)
	return {lo, hi}
}

interval_difference :: proc(x, y: Interval) -> Interval {
	lo, lo_wrap := intrinsics.overflow_sub(x.low, y.high)
	hi, hi_wrap := intrinsics.overflow_sub(x.high, y.low)
	if lo_wrap || x.low == min(i128) || y.high == max(i128) do lo = min(i128)
	if hi_wrap || x.high == max(i128) || y.low == min(i128) do hi = max(i128)
	return {lo, hi}
}

product_of :: proc(x, y: Interval) -> Interval {
	// Even an unknown integer multiplied by zero is exactly zero.
	if x.low == 0 && x.high == 0 || y.low == 0 && y.high == 0 do return {0, 0}
	product := Interval{max(i128), min(i128)}
	for m in ([2]i128{x.low, x.high}) do for n in ([2]i128{y.low, y.high}) {
		corner, too_big := intrinsics.overflow_mul(m, n)
		is_known := m != min(i128) && m != max(i128) && n != min(i128) && n != max(i128)
		if too_big || !is_known do return ANYTHING
		product = union_of(product, {corner, corner})
	}
	return product
}

is_inside :: proc(a, b: Interval) -> bool { return b.low <= a.low && a.high <= b.high }

// Mostly limits of a type. There are only a few of them, and Z3 needs longer to make one than to find it here.
big_number :: proc(n: i128) -> Term {
	@(static) known: map[i128]Term
	@(static) known_in: ^z3.Context
	if known_in != z3_context do known, known_in = {}, z3_context
	if n not_in known {
		context.allocator = permanent_allocator
		known[n] = z3.mk_numeral(z3_context, fmt.ctprint(n), int_sort)
	}
	return known[n]
}

is_between :: proc(a: Term, limits: Interval) -> Term {
	result := true_formula
	if limits.low != min(i128) do result = at_most(big_number(limits.low), a)
	if limits.high != max(i128) do result = and(result, at_most(a, big_number(limits.high)))
	return result
}

interval_of :: proc(value: Value) -> Interval {
	if n, known := known_integer(value.ast); known do return {n, n}
	if known, is_known := verifier.intervals[value.ast]; is_known do return known
	return ANYTHING if value.unbounded else limits_of(value.type)
}

// Only for something that is true wherever the number is used.
with_interval :: proc(value: Value, interval: Interval) -> Value {
	known := interval_of(value)
	verifier.intervals[value.ast] = {max(known.low, interval.low), min(known.high, interval.high)}
	return value
}

// No computer has that much memory, so a number that is about a length doesn't overflow at once.
MOST_ELEMENTS :: 1 << 60

// After make([]int, n) the length is n, but where n is something else it doesn't have to be a length. So only what follows from its parts is
// known about it, and where the parts come from: fresh_length(), or a function that always gives a length.
length_value :: proc(length: Term) -> Value {
	bounds: Bounds
	if is_number(length) || length in verifier.intervals do return int_value(length)
	is_from_function := function_kind(function_of(length)) == z3.OP_UNINTERPRETED && argument_count(length) > 0
	known := Interval{0, MOST_ELEMENTS} if is_from_function else bounded(&bounds, length).interval // before there is an entry that it would find
	verifier.intervals[length] = known
	return int_value(length)
}

fresh_length :: proc(name: string) -> Term {
	length := fresh_constant(name, int_sort)
	verifier.intervals[length] = {0, MOST_ELEMENTS}
	return length
}
is_length :: proc(a: Term) -> Term { return is_between(a, {0, SMALL_LENGTH if verifier.is_small else MOST_ELEMENTS}) }
union_of :: proc(a, b: Interval) -> Interval { return {min(a.low, b.low), max(a.high, b.high)} }

fitted :: proc(type: ^Type, a: Term, interval: Interval) -> Value {
	limits := limits_inside(type)
	value := Value{type = type, ast = a}
	calculating := verifier.calculating
	verifier.calculating = {}
	if type.kind == .Int && type.range != .Int do return {type = type_int, ast = a, unbounded = true}
	if is_inside(interval, limits) do return with_interval(value, interval)
	if calculating.line != 0 {
		calculating.fits, calculating.unlimited = fits_type(type, a), a
		append(&verifier.calculations, calculating)
	}
	if is_unknown_number(type) do return to_int(value)
	turn := limits.high - limits.low + 1
	is_near := interval.low >= limits.low - turn && interval.high <= limits.high + turn
	if interval.high > limits.high do value.ast = if_then_else(less(big_number(limits.high), a), sub(a, big_number(turn)), value.ast)
	if interval.low < limits.low do value.ast = if_then_else(less(a, big_number(limits.low)), add(a, big_number(turn)), value.ast)
	if is_near do return value
	// Everything else is a mod, which Z3 isn't good at. So the cases from before are still there.
	lowest := big_number(limits.low)
	far := add(z3.mk_mod(z3_context, sub(a, lowest), big_number(turn)), lowest)
	value.ast = if_then_else(and(at_most(big_number(limits.low - turn), a), at_most(a, big_number(limits.high + turn))), value.ast, far)
	return value
}

unary :: proc(op: tokenizer.Token_Kind, value: Value) -> (result: Value, ok: bool) {
	#partial switch op {
	case .Add: return value, value.kind == .Int || value.kind == .Real
	case .Not: if value.kind == .Bool do return bool_value(not(value.ast)), true
	case .Xor:
		if value.kind == .Sized && with_bits_only() do return bits_value(value.type, z3.mk_bvnot(z3_context, value.ast)), true
		// '~x' is -x-1 in two's complement, for every x a machine word holds, so it needs no operator of its own and
		// it is exact wherever x is.
		if is_integer_type(value.type) {
			minus_one := Value{type = value.type, ast = int_const(-1), is_untyped = value.is_untyped}
			return binary(.Sub, minus_one, value)
		}
	case .Sub: if is_complex(value.type) do return make_struct(value.type, {unary(op, get_field(value, 0)) or_return, unary(op, get_field(value, 1)) or_return}), true
	else if ieee_float(value.type) do return {type = value.type, ast = z3.mk_fpa_neg(z3_context, value.ast)}, true
	else if value.kind == .Real {
		result = {type = value.type, ast = negated(value.ast)}
		if verifier.is_ieee && value.type == type_written && value.ast == real_zero() do result.negative_zero = !value.negative_zero
		return result, true
	}
	else if is_integer_type(value.type) {
		nothing := Value{type = value.type, ast = known_bits(value.type, 0) if is_bits(value.type) else int_const(0)}
		nothing.is_untyped = value.is_untyped
		return binary(.Sub, nothing, value)
	}
	}
	return
}

// Odin rounds towards zero, Z3 only does if the left side isn't negative: -7 / 2 = -(7 / 2), -7 % 2 = -(7 % 2)
towards_zero :: proc(operation: type_of(z3.mk_div), a, b: Term) -> Term {
	return if_then_else(at_most(int_const(0), a), operation(z3_context, a, b), sub(int_const(0), operation(z3_context, sub(int_const(0), a), b)))
}

// A sentinel is an open end, not a finite numerator to divide or a
// finite modulus to subtract one from. Zero divisors are checked separately.
nonnegative_quotient :: proc(x, y: Interval) -> Interval {
	if y.high <= 0 do return ANYTHING
	lo := 0 if y.high == max(i128) else x.low / y.high
	hi := max(i128) if x.high == max(i128) else x.high / max(y.low, 1)
	return {lo, hi}
}

nonnegative_remainder :: proc(x, y: Interval) -> Interval {
	if y.high <= 0 do return ANYTHING
	if x.high < y.low do return x
	return {0, x.high if y.high == max(i128) else min(x.high, y.high - 1)}
}

calculate :: proc(op: tokenizer.Token_Kind, left, right: Value) -> (value: Value, ok: bool) {
	a, b := left.ast, right.ast
	if formula := compared(op, a, b, less, at_most); formula != nil do return bool_value(formula), true
	#partial switch op {
	case .And, .Or, .Xor, .And_Not:
		if !is_unknown_number(left.type) do with_bits_only()
		return
	}
	is_unbounded := left.unbounded || right.unbounded
	if known := known_result(op, a, b); known != nil {
		if is_unbounded || is_known_inside(known, limits_inside(left.type)) do return {type = left.type, ast = known, unbounded = is_unbounded}, true
	}
	x, y := interval_of(left), interval_of(right)
	exact: Term
	interval := ANYTHING
	#partial switch op {
	case .Add: exact, interval = add(a, b), interval_sum(x, y)
	case .Sub: exact, interval = sub(a, b), interval_difference(x, y)
	case .Mul:
		exact = multiply(a, b)
		interval = product_of(x, y)
	case .Quo, .Mod, .Mod_Mod:
		operation := z3.mk_div if op == .Quo else z3.mk_mod
		is_positive := x.low >= 0 && y.low >= 0
		exact = operation(z3_context, a, b)
		if op == .Mod_Mod && !is_positive { // Odin rounds down there, so the result is never on the other side of 0 than b
			if y.low < 0 do exact = if_then_else(and(less(b, int_const(0)), not(equal(exact, int_const(0)))), add(exact, b), exact)
			interval = {min(plus(y.low, 1), 0), max(minus(y.high, 1), 0)}
			break
		}
		if is_positive {
			interval = nonnegative_quotient(x, y) if op == .Quo else nonnegative_remainder(x, y)
			break
		}
		exact = towards_zero(operation, a, b)
		magnitude := x if op == .Quo else y
		if magnitude.low == min(i128) || magnitude.high == max(i128) do break
		most := max(abs(magnitude.low), abs(magnitude.high)) - i128(op == .Mod)
		if most < 0 do break
		interval = {0 if op == .Mod && x.low >= 0 else -most, most}
	case: return
	}
	value = with_interval({type = left.type, ast = exact, unbounded = true}, interval) if is_unbounded else fitted(left.type, exact, interval)
	if (op == .Mod || op == .Mod_Mod) && is_unknown_number(left.type) do value.ast = exact // what is left is always smaller
	is_hard := op == .Mul && ast_kind(a) != .NUMERAL_AST || op == .Quo || op == .Mod || op == .Mod_Mod
	if is_hard && !verifier.is_revealing && ast_kind(b) != .NUMERAL_AST {
		interval = interval_of(value)
		value.ast = hidden(op, {type = left.type, ast = a, unbounded = is_unbounded}, {type = left.type, ast = b, unbounded = is_unbounded})
		value = with_interval(value, interval)
	}
	return value, true
}

convert_number :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if word, pending := value.special.(^Pending_Word); pending && value.is_untyped && type.kind == .Sized do return word_at_width(word, type)
	switch {
	case value.type == type && !value.unbounded:
		// int(1) has a type even though the conversion leaves its term alone.
		converted = value
		converted.is_untyped = false
		return converted, true
	case is_complex(type):
		parts := fields_of(value) if is_complex(value.type) else {value, to_real(untyped(int_const(0)), type_written) or_return}
		return make_struct(type, {convert_number(parts[0], type.record.fields[0].type) or_return, convert_number(parts[1], type.record.fields[1].type) or_return}), true
	case type.kind == .Real || value.kind == .Real: return convert_real(value, type)
	case !is_integer_type(type) || !is_integer_type(value.type): return
	// A conversion between fixed widths needs the same representation on both
	// sides. Retry with bit vectors so widening uses sign or zero extension.
	case type.kind == .Sized && value.kind == .Sized && is_bits(type) != is_bits(value.type):
		with_bits_only()
		return
	case !is_bits(value.type) && !is_bits(type): return fitted(type, value.ast, interval_of(value)), true
	case is_bits(value.type) && is_bits(type): return bits_value(type, resize_bits(value.ast, value.length, type.length, value.is_signed)), true
	case !is_bits(value.type):
		if before, is_known := verifier.converted[value.ast]; is_known && before.kind == .Sized do return convert_number(before, type)
		converted := bits_value(type, int_to_bits(value.ast, type))
		verifier.converted[converted.ast] = value
		return converted, true
	case:
		// A conversion to machine int takes the low 64 bits and interprets
		// those bits as signed. Keep that representation for a subsequent
		// cast back to a word, including when the high bit was set.
		if type == type_int && value.length >= 64 {
			word := bits_value(type_of_sized(64, true), resize_bits(value.ast, value.length, 64))
			number := bits_to_int(word.ast, true)
			verifier.converted[number] = word
			return int_value(number), true
		}
		number := bits_to_int(value.ast, value.is_signed)
		converted = fitted(type, number, limits_of(type if is_small(number) else value.type))
		if converted.ast == number do verifier.converted[number] = value
		return converted, true
	}
}

is_small :: proc(a: Term) -> bool {
	if _, known := known_number(a); known do return true
	if is_operation(a, z3.OP_ITE) do return is_small(argument(a, 1)) && is_small(argument(a, 2))
	return false
}

known_number_as :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if !is_known_inside(value.ast, limits_inside(type)) do return
	return {type = type, ast = int_to_bits(value.ast, type) if is_bits(type) else value.ast}, true
}
