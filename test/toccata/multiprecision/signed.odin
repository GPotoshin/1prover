package multiprecision

// Numbers with a sign, which is on its own here

/* @Verif
with_sign :: pred(x: Zahl, is_negative: bool) -> Zahl { -x if is_negative else x }
*/

// result = a + b, and the carry has the same sign as the result
// @Verif requires is_disjoint(result, a) && is_disjoint(result, b)
// @Verif requires len(result) == len(a) && len(b) == len(a)
// @Verif ensures with_sign(value(result, len(a)) + carry * power(len(a)), is_negative) == with_sign(value(a, len(a)), a_negative) + with_sign(value(b, len(b)), b_negative)
add_signed :: proc(result, a, b: []u64, a_negative, b_negative: bool) -> (is_negative: bool, carry: u64) {
	if a_negative == b_negative do return a_negative, add(result, a, b)
	if compare(a, b) >= 0 do return a_negative, sub(result, a, b)
	return b_negative, sub(result, b, a)
}

// result = a * b
// @Verif requires len(b) > 0 && len(result) == len(a) + len(b) && is_disjoint(result, a) && is_disjoint(result, b)
// @Verif ensures with_sign(value(result, len(result)), is_negative) == with_sign(value(a, len(a)), a_negative) * with_sign(value(b, len(b)), b_negative)
mul_signed :: proc(result, a, b: []u64, a_negative, b_negative: bool) -> (is_negative: bool) {
	mul(result, a, b)
	return a_negative != b_negative
}
