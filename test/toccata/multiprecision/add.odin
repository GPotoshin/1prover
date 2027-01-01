package multiprecision

import "core:math/bits"

/*
Whole numbers of any size as in GMP, after the proof in Why3 by Raphaël Rieu-Helft:
https://toccata.gitlabpages.inria.fr/toccata/gallery/multiprecision.en.html

A number is a slice of limbs, the smallest one first.
*/

/* @Verif
// 2^64 to the power of n
power :: func(n: Nat) -> Nat {
	1 if n == 0 else (1 << 64) * power(n - 1)
}
// the number that the first n limbs are
value :: func(a: []u64, n: Nat) -> Nat {
	0 if n == 0 else value(a, n - 1) + a[n-1] * power(n - 1)
}
*/

// @Verif ensures result == 0 ==> value(a, len(a)) == 0
// @Verif ensures result != 0 ==> value(a, len(a)) > 0
is_not_zero :: proc(a: []u64) -> int {
	for x in a do if x != 0 do return 1
	return 0
}

// -1 if a < b, 1 if a > b
// @Verif requires len(a) == len(b)
// @Verif ensures result == 0 ==> value(a, len(a)) == value(b, len(b))
// @Verif ensures result < 0 ==> value(a, len(a)) < value(b, len(b))
// @Verif ensures result > 0 ==> value(a, len(a)) > value(b, len(b))
compare :: proc(a, b: []u64) -> int {
	for i := len(a) - 1; i >= 0; i -= 1 {
		if a[i] < b[i] do return -1
		if a[i] > b[i] do return 1
	}
	return 0
}

// result = a + b, and what doesn't fit is returned
// @Verif requires is_disjoint(result, a) && is_disjoint(result, b)
// @Verif requires len(result) == len(a) && len(b) == len(a)
// @Verif ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) + value(b, len(a)) && carry <= 1
add :: proc(result, a, b: []u64) -> (carry: u64) {
	for i in 0..<len(a) do result[i], carry = bits.add_u64(a[i], b[i], carry)
	return
}

// result = a + x
// @Verif requires len(a) > 0 && len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) + x && carry <= 1
add_limb :: proc(result, a: []u64, x: u64) -> (carry: u64) {
	carry = x
	for i in 0..<len(a) do result[i], carry = bits.add_u64(a[i], carry, 0)
	return
}

// a += b
// @Verif requires is_disjoint(a, b) && len(a) == len(b)
// @Verif ensures value(a, len(a)) + carry * power(len(a)) == value(old(a), len(a)) + value(b, len(a)) && carry <= 1
add_to :: proc(a, b: []u64) -> (carry: u64) {
	for i in 0..<len(a) do a[i], carry = bits.add_u64(a[i], b[i], carry)
	return
}
