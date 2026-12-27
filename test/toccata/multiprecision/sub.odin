package multiprecision

import "core:math/bits"

// result = a - b, and what is missing is returned
// @Verif requires is_disjoint(result, a) && is_disjoint(result, b)
// @Verif requires len(result) == len(a) && len(b) == len(a)
// @Verif ensures value(result, len(a)) - borrow * power(len(a)) == value(a, len(a)) - value(b, len(a)) && borrow <= 1
sub :: proc(result, a, b: []u64) -> (borrow: u64) {
	for i in 0..<len(a) do result[i], borrow = bits.sub_u64(a[i], b[i], borrow)
	return
}

// result = a - x
// @Verif requires len(a) > 0 && len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) - borrow * power(len(a)) == value(a, len(a)) - x && borrow <= 1
sub_limb :: proc(result, a: []u64, x: u64) -> (borrow: u64) {
	borrow = x
	for i in 0..<len(a) do result[i], borrow = bits.sub_u64(a[i], borrow, 0)
	return
}
