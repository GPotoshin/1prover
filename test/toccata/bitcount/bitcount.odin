package bitcount

import "base:intrinsics"

// @Verif ensures result == intrinsics.count_ones(n)
count_8 :: proc(n: u8) -> u8 {
	x := n - (n >> 1 & 0x55)
	x = (x & 0x33) + (x >> 2 & 0x33)
	return (x + x >> 4) & 0x0f
}

// @Verif ensures result == intrinsics.count_ones(n)
count_32 :: proc(n: u32) -> u32 {
	x := n - (n >> 1 & 0x55555555)
	x = (x & 0x33333333) + (x >> 2 & 0x33333333)
	x = (x + x >> 4) & 0x0f0f0f0f
	x += x >> 8
	x += x >> 16
	return x & 0x3f
}

// How many bits are different
// @Verif ensures result == intrinsics.count_ones(a ~ b)
hamming_distance :: proc(a, b: u32) -> u32 { return count_32(a ~ b) }

/* @Verif
distance :: pred(a, b: u32) -> u32 { intrinsics.count_ones(a ~ b) }
is_symmetric :: lemma(a, b: u32) { ensures distance(a, b) == distance(b, a) }
is_separate :: lemma(a, b: u32) { ensures (distance(a, b) == 0) == (a == b) }
is_triangle :: lemma(a, b, c: u32) { ensures distance(a, c) <= distance(a, b) + distance(b, c) }
is_even :: pred(n: u32) -> bool { intrinsics.count_ones(n) % 2 == 0 }
// So one wrong bit, or any odd number of them, is always noticed.
is_noticed :: lemma(a, b: u32) { ensures (is_even(a) != is_even(b)) == (distance(a, b) % 2 == 1) }
*/

// A character with 7 bits gets a highest bit such that the number of ones is even.
// @Verif requires b < 1 << 31
// @Verif ensures result & 0x7fffffff == b && is_even(result)
with_parity :: proc(b: u32) -> u32 { return b | count_32(b) << 31 }
