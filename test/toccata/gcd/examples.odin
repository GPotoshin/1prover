package gcd

import "core:fmt"

// The greatest common divisor three ways: Euclid by recursion, Euclid with a loop, and the binary
// one that only halves and subtracts, never divides. The run checks all three against the meaning
// of "greatest common divisor" instead of against a table of answers.
// odin run test/toccata/gcd
main :: proc() {
	// d divides both, and every number that divides both divides d; 0 divides only 0
	is_gcd :: proc(d, u, v: int) -> bool {
		if d == 0 do return u == 0 && v == 0
		if u % d != 0 || v % d != 0 do return false
		for k in 1 ..= max(u, v) do if u % k == 0 && v % k == 0 && d % k != 0 do return false
		return true
	}

	for pair in ([][2]int{{12, 18}, {240, 46}, {17, 5}, {270, 192}, {0, 9}, {9, 0}, {0, 0}}) {
		u, v := pair[0], pair[1]
		by_recursion := euclid(u, v)
		by_loop := euclid_by_loop(u, v)
		with_halves := binary_gcd(u, v)
		fmt.println(u, v, by_recursion, by_loop, with_halves)
		assert(by_recursion == by_loop && by_loop == with_halves)
		assert(is_gcd(by_recursion, u, v))
	}

	// two that are one apart are always each other's only common divisor
	assert(euclid(1000, 999) == 1 && binary_gcd(1000, 999) == 1)
}
