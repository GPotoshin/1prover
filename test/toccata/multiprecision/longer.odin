package multiprecision

import "core:math/bits"

// result = a + b, where b can be shorter
// @Verif requires is_disjoint(result, a) && is_disjoint(result, b)
// @Verif requires len(b) <= len(a) && len(result) == len(a)
// @Verif ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) + value(b, len(b)) && carry <= 1
add_shorter :: proc(result, a, b: []u64) -> (carry: u64) {
	carry = add(result[:len(b)], a[:len(b)], b)
	for i in len(b)..<len(a) do result[i], carry = bits.add_u64(a[i], 0, carry)
	return
}

// result = a - b, where b can be shorter
// @Verif requires is_disjoint(result, a) && is_disjoint(result, b)
// @Verif requires len(b) <= len(a) && len(result) == len(a)
// @Verif ensures value(result, len(a)) - borrow * power(len(a)) == value(a, len(a)) - value(b, len(b)) && borrow <= 1
sub_shorter :: proc(result, a, b: []u64) -> (borrow: u64) {
	borrow = sub(result[:len(b)], a[:len(b)], b)
	for i in len(b)..<len(a) do result[i], borrow = bits.sub_u64(a[i], 0, borrow)
	return
}
