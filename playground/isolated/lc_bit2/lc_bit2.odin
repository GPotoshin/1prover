package lc_bit2

import "base:intrinsics"

/* @Verif
ensures result == (n > 0 && exists k in 0..<64 :: n == (u64(1) << u64(k)))
*/
is_power_of_two_u64 :: proc(n: u64) -> bool {
	return n > 0 && (n & (n - 1)) == 0
}

/* @Verif
ensures result == int(intrinsics.count_ones(n))
*/
hamming_weight_u64 :: proc(n: u64) -> int {
	x := n
	count := 0
	// @Verif invariant count + int(intrinsics.count_ones(x)) == int(intrinsics.count_ones(n))
	// @Verif decreases int(intrinsics.count_ones(x))
	for x != 0 {
		x = x & (x - 1)
		count += 1
	}
	return count
}

/* @Verif
requires len(nums) % 2 == 1
ensures true
*/
single_number_u64 :: proc(nums: []u64) -> u64 {
	acc: u64 = 0
	for x in nums {
		acc = acc ~ x
	}
	return acc
}
