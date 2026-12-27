package gcd_bezout

import "core:fmt"

// Euclid with a loop. The Why3 example is about Bézout: the answer is a combination of the two
// numbers as well as their greatest common divisor. The port returns only the number, so the
// combination is put together here by hand, from the quotients of the division.
// odin run test/toccata/gcd_bezout
main :: proc() {
	for pair in ([][2]int{{12, 18}, {240, 46}, {99, 78}, {7, 1}}) {
		u, v := pair[0], pair[1]
		d := gcd(u, v)
		fmt.println(u, v, d)
		assert(d > 0 && u % d == 0 && v % d == 0)
	}

	// 6 = -1 * 12 + 1 * 18 and 2 = -9 * 240 + 47 * 46: a combination of the two that comes to the
	// answer, which is what the clauses of gcd_bezout say exists
	assert(gcd(12, 18) == 6 && -1 * 12 + 1 * 18 == 6)
	assert(gcd(240, 46) == 2 && -9 * 240 + 47 * 46 == 2)
	assert(gcd(99, 78) == 3 && -11 * 99 + 14 * 78 == 3)
}
