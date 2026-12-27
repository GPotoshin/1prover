package multiprecision

import "core:math/bits"

// result = a * x
// @Verif requires len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) * x
mul_limb :: proc(result, a: []u64, x: u64) -> (carry: u64) {
	for i in 0..<len(a) {
		high, low := bits.mul_u64(a[i], x)
		more: u64
		result[i], more = bits.add_u64(low, carry, 0)
		carry = high + more
	}
	return
}

// result += a * x
// @Verif requires len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) + carry * power(len(a)) == value(old(result), len(a)) + value(a, len(a)) * x
add_mul_limb :: proc(result, a: []u64, x: u64) -> (carry: u64) {
	for i in 0..<len(a) {
		high, low := bits.mul_u64(a[i], x)
		sum, more := bits.add_u64(low, carry, 0)
		carry = high + more
		result[i], more = bits.add_u64(result[i], sum, 0)
		carry += more
	}
	return
}

// result -= a * x
// @Verif requires len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) - borrow * power(len(a)) == value(old(result), len(a)) - value(a, len(a)) * x
sub_mul_limb :: proc(result, a: []u64, x: u64) -> (borrow: u64) {
	for i in 0..<len(a) {
		high, low := bits.mul_u64(a[i], x)
		sum, more := bits.add_u64(low, borrow, 0)
		borrow = high + more
		result[i], more = bits.sub_u64(result[i], sum, 0)
		borrow += more
	}
	return
}

// result = a * b, the way it is done on paper
// @Verif requires len(b) > 0 && len(result) == len(a) + len(b) && is_disjoint(result, a) && is_disjoint(result, b)
// @Verif ensures value(result, len(result)) == value(a, len(a)) * value(b, len(b))
mul :: proc(result, a, b: []u64) {
	result[len(a)] = mul_limb(result[:len(a)], a, b[0])
	for j in 1..<len(b) do result[len(a)+j] = add_mul_limb(result[j:][:len(a)], a, b[j])
}
