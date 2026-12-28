package ieee_guards

import "core:math"

// @Verif ensures result == fp_is_nan(x)
unordered :: proc(x: f64) -> bool { return x != x }

// @Verif ensures result == (!fp_is_nan(x) && !fp_is_nan(y))
ordered :: proc(x, y: f32) -> bool { return x <= y || x > y }

// @Verif requires fp_is_finite(x) && x != 0
// @Verif ensures result == 1
self_ratio :: proc(x: f64) -> f64 { return x / x }

// @Verif requires x == 0
// @Verif ensures fp_is_inf(result)
// @Verif ensures (result < 0) == fp_is_negative_zero(x)
reciprocal_zero :: proc(x: f32) -> f32 { return 1 / x }

// @Verif requires x == 0
// @Verif ensures result == x && fp_is_negative_zero(result) != fp_is_negative_zero(x)
flip_zero :: proc(x: f64) -> f64 { return -x }

// @Verif ensures fp_is_nan(result) == fp_is_nan(x)
// @Verif ensures !fp_is_nan(x) ==> result >= 0
magnitude :: proc(x: f32) -> f32 { return abs(x) }

// @Verif ensures fp_is_nan(result) == fp_is_nan(x)
// @Verif ensures !fp_is_nan(x) ==> result == x
widen_back :: proc(x: f32) -> f32 { return f32(f64(x)) }

// @Verif ensures result == 16777216
ties_even :: proc() -> f32 { x: f32 = 16777216; return x + 1 }

// @Verif ensures result == 9007199254740992
double_tie :: proc() -> f64 { x: f64 = 9007199254740992; return x + 1 }

// @Verif requires x == 16777217
// @Verif ensures result == 16777216
from_unsigned :: proc(x: u32) -> f32 { return f32(x) }

// @Verif requires x == -16777217
// @Verif ensures result == -16777216
from_signed :: proc(x: i32) -> f32 { return f32(x) }

// @Verif requires x == max(f32)
// @Verif ensures fp_is_inf(result) && result > 0
overflow :: proc(x: f32) -> f32 { return x * 2 }

// @Verif ensures x == x
reflexive_wrong :: proc(x: f64) {}

// @Verif ensures result == 1
self_ratio_wrong :: proc(x: f64) -> f64 { return x / x }

// @Verif requires x == 0
// @Verif ensures result > 0
zero_sign_wrong :: proc(x: f32) -> f32 { return 1 / x }

// @Verif requires fp_is_finite(x)
// @Verif ensures fp_is_finite(result)
overflow_wrong :: proc(x: f32) -> f32 { return x * 2 }

// @Verif requires x > 0 && fp_is_finite(x)
// @Verif ensures result > 0
underflow_wrong :: proc(x: f64) -> f64 { return x / 2 }

// @Verif ensures fp_is_negative_zero(result)
negative_literal :: proc() -> f64 { return -0.0 }

main :: proc() {
	assert(math.sign_bit(negative_literal()))
	nan := transmute(f64)u64(0x7ff8_0000_0000_0000)
	negative := transmute(f32)u32(1<<31)
	assert(unordered(nan) && !ordered(f32(nan), 0))
	assert(self_ratio(3) == 1 && math.is_nan(self_ratio_wrong(0)))
	assert(reciprocal_zero(negative) < 0 && zero_sign_wrong(negative) < 0)
	assert(math.sign_bit(flip_zero(0)))
	assert(magnitude(-1) == 1 && math.is_nan(widen_back(f32(nan))))
	assert(ties_even() == from_unsigned(16777217) && ties_even() == -from_signed(-16777217))
	assert(double_tie() == 9007199254740992)
	assert(math.is_inf(overflow_wrong(max(f32))))
	assert(underflow_wrong(transmute(f64)u64(1)) == 0)
}

// Both additions round to the same value with different rounding errors.
// @Verif requires x == 16777216 && y == 0
// @Verif ensures x + 1 != x + y
rounding_wrong :: proc(x, y: f32) {}
