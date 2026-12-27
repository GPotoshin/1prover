package multiprecision

import "core:math/bits"

// result = a / x, and the rest is returned
// @Verif requires x > 0 && len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) * x + rest == value(a, len(a)) && rest < x
div_limb :: proc(result, a: []u64, x: u64) -> (rest: u64) {
	// @Verif invariant (value(result, len(a)) - value(result, i + 1)) * x + rest * power(i + 1) + value(a, i + 1) == value(a, len(a)) && rest < x
	for i := len(a) - 1; i >= 0; i -= 1 do result[i], rest = bits.div_u64(rest, a[i], x)
	return
}
