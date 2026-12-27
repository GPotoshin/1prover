package bits_real

import "base:intrinsics"

/* @Verif
requires x > 0
ensures u64(1) << res <= x
*/
log2_u64 :: proc "contextless" (x: u64) -> (res: u64) {
	return (8*size_of(u64)-1) - intrinsics.count_leading_zeros(x)
}

/* @Verif
ensures result == rotate_left64(x, k)
*/
rotate_left64 :: proc "contextless" (x: u64, k: int) -> u64 {
	n :: 64
	s := uint(k) & (n-1)
	return x << s | x >> (n-s)
}

/* @Verif
ensures result == (x > 0 && (x & (x - 1)) == 0)
*/
is_power_of_two_u64 :: proc "contextless" (x: u64) -> bool {
	return x > 0 && (x & (x - 1)) == 0
}

/* @Verif
ensures result == (x > 0 && exists k in 0..<63 :: u64(x) == u64(1) << u64(k))
*/
is_power_of_two_int :: proc "contextless" (x: int) -> bool {
	return x > 0 && (x & (x - 1)) == 0
}

/* @Verif
ensures result >= x
ensures result == 0 || (result & (result - 1)) == 0
*/
next_power_of_two_u64 :: proc "contextless" (x: u64) -> u64 {
	if x <= 1 {
		return 1
	}
	v := x - 1
	v = v | (v >> 1)
	v = v | (v >> 2)
	v = v | (v >> 4)
	v = v | (v >> 8)
	v = v | (v >> 16)
	v = v | (v >> 32)
	return v + 1
}
