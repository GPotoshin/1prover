package support

import ff_builtin "base:builtin"
import ff_intrinsics "base:intrinsics"
import ff_math "core:math"

/*
The numbers in a #Real clause. The exact sum or product of two floats is a sum of a few floats again (Shewchuk, Adaptive Precision
Floating-Point Arithmetic and Fast Robust Geometric Predicates). What can't be written down like that, as 1.0 / 3 or exp(x), is not further away
than 'off'. If that leaves open which one of two numbers is smaller then the run says nothing about the clause.
*/
FF_PARTS :: 12

FF_Real :: struct {
	parts: [FF_PARTS]f64, // from the smallest to the largest, and none has bits in common with another one
	count: int,
	off: f64,
}

FF_Complex :: struct { re, im: FF_Real }

ff_more :: proc(x: f64) -> f64 { return x * (1 + 1e-15) + 1e-322 }

// The parts together. 1 and -0.49 have no bits in common either, so the largest one can be twice as large as all of them.
ff_about :: proc(a: FF_Real) -> (x: f64) {
	for i in 0..<a.count do x += a.parts[i]
	return
}
ff_most :: proc(a: FF_Real) -> f64 { return ff_builtin.abs(ff_about(a)) * (1 + 1e-14) }
ff_least :: proc(a: FF_Real) -> f64 { return ff_builtin.abs(ff_about(a)) * (1 - 1e-14) }

ff_grow :: proc(a: ^FF_Real, x: f64) {
	parts: [FF_PARTS + 1]f64
	sum, count := x, 0
	for part in a.parts[:a.count] {
		next := sum + part
		rest := next - sum
		if error := (sum - (next - rest)) + (part - rest); error != 0 {
			parts[count] = error
			count += 1
		}
		sum = next
	}
	if sum != 0 {
		parts[count] = sum
		count += 1
	}
	if !(ff_builtin.abs(sum) <= ff_builtin.max(f64)) do ff_lose()
	from := ff_builtin.max(count - FF_PARTS, 0)
	if from > 0 do a.off = ff_more(a.off + ff_builtin.abs(parts[0]))
	ff_builtin.copy(a.parts[:], parts[from:count])
	a.count = count - from
}

ff_real :: proc(x: $T) -> (a: FF_Real) {
	when T == FF_Real do return x
	else when ff_intrinsics.type_is_integer(T) {
		left := u128(x) if x >= 0 else ~u128(i128(x)) + 1
		for i in 0..<3 {
			ff_grow(&a, f64(u64(left & (1 << 53 - 1))) * ff_math.ldexp(f64(1), 53 * i) * (1 if x >= 0 else -1))
			left >>= 53
		}
		return a
	} else {
		if ff_math.is_nan(x) || ff_math.is_inf(x) do ff_lose()
		else do ff_grow(&a, f64(x))
		return a
	}
}

// A number that is written down: the float beside it, and the one beside what is left
ff_near :: proc(bits, rest: u64) -> (a: FF_Real) {
	ff_grow(&a, transmute(f64)rest)
	ff_grow(&a, transmute(f64)bits)
	if rest != 0 do a.off = ff_more(ff_builtin.abs(transmute(f64)rest) * 3e-16)
	return
}

ff_plus_real :: proc(a, b: FF_Real) -> FF_Real {
	sum := a
	for i in 0..<b.count do ff_grow(&sum, b.parts[i])
	if b.off != 0 do sum.off = ff_more(sum.off + b.off)
	return sum
}

ff_minus_real :: proc(a, b: FF_Real) -> FF_Real { return ff_plus_real(a, ff_with_other_sign(b)) }

ff_with_other_sign :: proc(a: FF_Real) -> FF_Real {
	a := a
	for &part in a.parts[:a.count] do part = -part
	return a
}

ff_times_real :: proc(a, b: FF_Real) -> (product: FF_Real) {
	a, b := a, b
	for x in a.parts[:a.count] do for y in b.parts[:b.count] {
		high := x * y
		low := ff_intrinsics.fused_mul_add(x, y, -high)
		if ff_builtin.abs(high) < 1e-290 do product.off = ff_more(product.off + 1e-320) // the low part may be too small for a float
		ff_grow(&product, low)
		ff_grow(&product, high)
	}
	if a.off != 0 || b.off != 0 do product.off = ff_more(product.off + ff_more(a.off * ff_most(b)) + ff_more(b.off * ff_most(a)) + ff_more(a.off * b.off))
	return
}

ff_over_real :: proc(a, b: FF_Real) -> (quotient: FF_Real) {
	least := ff_least(b) - b.off
	if !(least > 0) {
		ff_lose()
		return
	}
	rest, by := a, b
	rest.off, by.off = 0, 0
	for _ in 0..<4 do if rest.count > 0 {
		digit := FF_Real{count = 1}
		digit.parts[0] = ff_about(rest) / ff_about(by)
		if digit.parts[0] == 0 do break
		ff_grow(&quotient, digit.parts[0])
		rest = ff_minus_real(rest, ff_times_real(digit, by))
	}
	if missing := ff_most(rest) + rest.off + a.off + b.off * ff_most(quotient); missing != 0 do quotient.off = ff_more(quotient.off + ff_more(ff_more(missing) / least))
	return
}

// -1, 0 or 1
ff_order :: proc(a, b: FF_Real) -> int {
	difference := ff_minus_real(a, b)
	top := ff_about(difference)
	if difference.off != 0 && !(ff_least(difference) > difference.off) {
		ff_lose()
		return 0
	}
	return -1 if top < 0 else 1 if top > 0 else 0
}

ff_exact_sum :: proc{ff_sum_of_integers, ff_sum_of_reals, ff_sum_of_complex}
ff_exact_difference :: proc{ff_difference_of_integers, ff_difference_of_reals, ff_difference_of_complex}
ff_exact_product :: proc{ff_product_of_integers, ff_product_of_reals, ff_product_of_complex}
ff_exact_quotient :: proc{ff_quotient_of_integers, ff_quotient_of_reals, ff_quotient_of_complex}
ff_exact_less :: proc{ff_less_of_reals, ff_less_of_others}
ff_exact_same :: proc{ff_same_reals, ff_same_others, ff_same_complex}

// A Complex, or a complex64 and the others of Odin. The other one may be any number.
ff_complex :: proc(x: $T) -> FF_Complex {
	when T == FF_Complex do return x
	else when ff_intrinsics.type_is_complex(T) do return {ff_real(ff_builtin.real(x)), ff_real(ff_builtin.imag(x))}
	else do return {ff_real(x), {}}
}
ff_times_i :: proc(x: $T) -> FF_Complex { return {{}, ff_real(x)} }
ff_exact_complex :: proc(x: $A, y: $B) -> FF_Complex { return {ff_real(x), ff_real(y)} }
ff_exact_real :: proc(z: $T) -> FF_Real { return ff_complex(z).re }
ff_exact_imag :: proc(z: $T) -> FF_Real { return ff_complex(z).im }
ff_exact_conj :: proc(z: $T) -> FF_Complex { z := ff_complex(z); return {z.re, ff_with_other_sign(z.im)} }
ff_sum_of_complex :: proc(a: $A, b: $B) -> FF_Complex where A == FF_Complex || B == FF_Complex || ff_intrinsics.type_is_complex(A) || ff_intrinsics.type_is_complex(B) {
	a, b := ff_complex(a), ff_complex(b)
	return {ff_plus_real(a.re, b.re), ff_plus_real(a.im, b.im)}
}
ff_difference_of_complex :: proc(a: $A, b: $B) -> FF_Complex where A == FF_Complex || B == FF_Complex || ff_intrinsics.type_is_complex(A) || ff_intrinsics.type_is_complex(B) {
	a, b := ff_complex(a), ff_complex(b)
	return {ff_minus_real(a.re, b.re), ff_minus_real(a.im, b.im)}
}
ff_product_of_complex :: proc(a: $A, b: $B) -> FF_Complex where A == FF_Complex || B == FF_Complex || ff_intrinsics.type_is_complex(A) || ff_intrinsics.type_is_complex(B) {
	a, b := ff_complex(a), ff_complex(b)
	return {ff_minus_real(ff_times_real(a.re, b.re), ff_times_real(a.im, b.im)), ff_plus_real(ff_times_real(a.re, b.im), ff_times_real(a.im, b.re))}
}
ff_quotient_of_complex :: proc(a: $A, b: $B) -> FF_Complex where A == FF_Complex || B == FF_Complex || ff_intrinsics.type_is_complex(A) || ff_intrinsics.type_is_complex(B) {
	size := ff_size_squared(ff_complex(b))
	top := ff_product_of_complex(ff_complex(a), ff_exact_conj(b))
	return {ff_over_real(top.re, size), ff_over_real(top.im, size)}
}
ff_same_complex :: proc(a: $A, b: $B) -> bool where A == FF_Complex || B == FF_Complex || ff_intrinsics.type_is_complex(A) || ff_intrinsics.type_is_complex(B) {
	a, b := ff_complex(a), ff_complex(b)
	return ff_order(a.re, b.re) == 0 && ff_order(a.im, b.im) == 0
}
ff_size_squared :: proc(z: FF_Complex) -> FF_Real { return ff_plus_real(ff_times_real(z.re, z.re), ff_times_real(z.im, z.im)) }

ff_fitting :: proc($T: typeid, n: i128) -> T {
	if n < i128(ff_builtin.min(T)) || n > i128(ff_builtin.max(T)) do ff_lose()
	return T(n)
}
ff_sum_of_integers :: proc(a: $A, b: $B) -> A where ff_intrinsics.type_is_integer(A), ff_intrinsics.type_is_integer(B) { return ff_fitting(A, ff_plus(i128(a), i128(b))) }
ff_difference_of_integers :: proc(a: $A, b: $B) -> A where ff_intrinsics.type_is_integer(A), ff_intrinsics.type_is_integer(B) { return ff_fitting(A, ff_minus(i128(a), i128(b))) }
ff_product_of_integers :: proc(a: $A, b: $B) -> A where ff_intrinsics.type_is_integer(A), ff_intrinsics.type_is_integer(B) { return ff_fitting(A, ff_times(i128(a), i128(b))) }
ff_quotient_of_integers :: proc(a: $A, b: $B) -> A where ff_intrinsics.type_is_integer(A), ff_intrinsics.type_is_integer(B) { return ff_fitting(A, i128(a) / ff_not_zero(i128(b))) }
ff_sum_of_reals :: proc(a: $A, b: $B) -> FF_Real where !(ff_intrinsics.type_is_integer(A) && ff_intrinsics.type_is_integer(B)), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_plus_real(ff_real(a), ff_real(b)) }
ff_difference_of_reals :: proc(a: $A, b: $B) -> FF_Real where !(ff_intrinsics.type_is_integer(A) && ff_intrinsics.type_is_integer(B)), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_minus_real(ff_real(a), ff_real(b)) }
ff_product_of_reals :: proc(a: $A, b: $B) -> FF_Real where !(ff_intrinsics.type_is_integer(A) && ff_intrinsics.type_is_integer(B)), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_times_real(ff_real(a), ff_real(b)) }
ff_quotient_of_reals :: proc(a: $A, b: $B) -> FF_Real where !(ff_intrinsics.type_is_integer(A) && ff_intrinsics.type_is_integer(B)), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_over_real(ff_real(a), ff_real(b)) }
ff_less_of_reals :: proc(a: $A, b: $B, inclusive: bool) -> bool where A == FF_Real || ff_intrinsics.type_is_float(A) || B == FF_Real || ff_intrinsics.type_is_float(B) { return ff_order(ff_real(a), ff_real(b)) < int(inclusive) }
ff_less_of_others :: proc(a: $A, b: $B, inclusive: bool) -> bool where A != FF_Real, !ff_intrinsics.type_is_float(A), B != FF_Real, !ff_intrinsics.type_is_float(B) { return ff_less(a, b, inclusive) }
ff_same_reals :: proc(a: $A, b: $B) -> bool where A == FF_Real || ff_intrinsics.type_is_float(A) || B == FF_Real || ff_intrinsics.type_is_float(B), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_order(ff_real(a), ff_real(b)) == 0 }
ff_same_others :: proc(a: $A, b: $B) -> bool where A != FF_Real, !ff_intrinsics.type_is_float(A), B != FF_Real, !ff_intrinsics.type_is_float(B), A != FF_Complex, B != FF_Complex, !ff_intrinsics.type_is_complex(A), !ff_intrinsics.type_is_complex(B) { return ff_same(a, b) }

ff_exact_minus :: proc(a: $T) -> T {
	when T == FF_Real do return ff_with_other_sign(a)
	else when T == FF_Complex do return {ff_with_other_sign(a.re), ff_with_other_sign(a.im)}
	else do return -a
}
ff_exact_abs :: proc{ff_abs_of_real, ff_abs_of_complex}
ff_abs_of_complex :: proc(z: $T) -> FF_Real where T == FF_Complex || ff_intrinsics.type_is_complex(T) { return ff_exact_sqrt(ff_size_squared(ff_complex(z))) }
ff_abs_of_real :: proc(a: $T) -> T where T != FF_Complex, !ff_intrinsics.type_is_complex(T) { when T == FF_Real do return ff_with_other_sign(a) if ff_order(a, {}) < 0 else a; else do return ff_builtin.abs(a) }

ff_exact_min :: proc{ff_min_same, ff_min_mixed}
ff_exact_max :: proc{ff_max_same, ff_max_mixed}
ff_min_same :: proc(a, b: $T) -> T where ff_builtin.size_of(T) > 0 { return b if ff_exact_less(b, a, false) else a }
ff_max_same :: proc(a, b: $T) -> T where ff_builtin.size_of(T) > 0 { return b if ff_exact_less(a, b, false) else a }
ff_min_mixed :: proc(a: $A, b: $B) -> FF_Real where A != B { return ff_min_same(ff_real(a), ff_real(b)) }
ff_max_mixed :: proc(a: $A, b: $B) -> FF_Real where A != B { return ff_max_same(ff_real(a), ff_real(b)) }

// f64(x + y) is the nearest one to the exact sum.
ff_rounded :: proc{ff_rounded_real, ff_rounded_complex}
ff_rounded_complex :: proc($F: typeid, a: $T) -> F where ff_intrinsics.type_is_complex(F) {
	z := ff_complex(a)
	when F == complex32 do return ff_builtin.complex(ff_rounded_real(f16, z.re), ff_rounded_real(f16, z.im))
	else when F == complex64 do return ff_builtin.complex(ff_rounded_real(f32, z.re), ff_rounded_real(f32, z.im))
	else do return ff_builtin.complex(ff_rounded_real(f64, z.re), ff_rounded_real(f64, z.im))
}
ff_rounded_real :: proc($F: typeid, a: $T) -> F where !ff_intrinsics.type_is_complex(F) {
	when T != FF_Real do return F(a)
	else {
		x := F(ff_about(a))
		if ff_math.is_inf(x) do ff_lose()
		best := x
		for other in ([2]F{ff_math.nextafter(x, ff_builtin.max(F)), ff_math.nextafter(x, ff_builtin.min(F))}) {
			switch ff_order(ff_exact_abs(ff_minus_real(a, ff_real(other))), ff_exact_abs(ff_minus_real(a, ff_real(best)))) {
			case -1: best = other
			case 0: if (transmute(u16)f16(other) if F == f16 else u16(transmute(u32)f32(other) & 1) if F == f32 else u16(transmute(u64)f64(other) & 1)) & 1 == 0 do best = other
			}
		}
		return best
	}
}

// The functions of the C library are not further away than a few units in the last place.
FF_LAST :: 1e-15

ff_exact_exp :: proc(x: $T) -> (y: FF_Real) {
	a := ff_real(x)
	near := ff_math.exp(ff_about(a))
	ff_grow(&y, near)
	away := ff_away(a)
	if !(away < 1e-3) do ff_lose()
	y.off = ff_more(near * (FF_LAST + 2 * away))
	return
}

ff_exact_ln :: proc(x: $T) -> (y: FF_Real) {
	a := ff_real(x)
	near := ff_about(a)
	if !(ff_least(a) > a.off) || near < 0 || ff_away(a) > near * 1e-3 {
		ff_lose()
		return
	}
	ff_grow(&y, ff_math.ln(near))
	y.off = ff_more(ff_builtin.abs(ff_about(y)) * FF_LAST + 2 * ff_away(a) / near)
	return
}

ff_exact_log2 :: proc(x: $T) -> FF_Real { return ff_over_real(ff_exact_ln(x), ff_exact_ln(f64(2))) }

ff_exact_sqrt :: proc(x: $T) -> (y: FF_Real) {
	a := ff_real(x)
	if ff_order(a, {}) < 0 do ff_lose()
	if a.count == 0 || ff_about(a) <= 0 do return
	near := ff_math.sqrt(ff_about(a))
	ff_grow(&y, near)
	// sqrt(a) - y is (a - y^2) / (sqrt(a) + y)
	ff_grow(&y, ff_about(ff_minus_real(a, ff_times_real(y, y))) / (2 * near))
	rest := ff_minus_real(a, ff_times_real(y, y))
	if missing := ff_most(rest) + rest.off; missing != 0 do y.off = ff_more(ff_more(missing) / ff_least(y))
	return
}

ff_exact_cos :: proc(x: $T) -> (y: FF_Real) {
	a := ff_real(x)
	ff_grow(&y, ff_math.cos(ff_about(a)))
	y.off = ff_more(FF_LAST + ff_away(a))
	return
}

ff_away :: proc(a: FF_Real) -> f64 { return ff_more(a.off + ff_most(ff_minus_real(a, ff_real(ff_about(a))))) } // from ff_about(a)
