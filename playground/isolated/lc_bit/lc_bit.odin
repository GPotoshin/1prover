package lc_bit

import "base:intrinsics"

/* @Verif
ensures result == (n > 0 && exists k in 0..<63 :: Zahl(n) == 1 << k)
*/
is_power_of_two :: proc(n: int) -> bool {
	return n > 0 && (n & (n - 1)) == 0
}

/* @Verif
ensures result == int(intrinsics.count_ones(n))
*/
hamming_weight :: proc(n: u64) -> int {
	x := n
	count := 0
	for x != 0 {
		x &= x - 1
		count += 1
	}
	return count
}

/* @Verif
requires len(nums) % 2 == 1
ensures true
*/
single_number_smoke :: proc(nums: []int) -> int {
	acc := 0
	for x in nums {
		acc ~= x
	}
	return acc
}
