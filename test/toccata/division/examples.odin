package division

import "core:fmt"

// The Why3 example division: division by subtracting again and again, and Hoare's procedure of 1969 with the remainder.
// odin run test/toccata/division
main :: proc() {
	// Quotient only.
	fmt.println("17 / 5 =", division(17, 5), "0 / 5 =", division(0, 5), "3 / 8 =", division(3, 8))
	assert(division(17, 5) == 3)
	assert(division(0, 5) == 0) // the loop body never runs
	assert(division(3, 8) == 0) // a is smaller than b
	assert(division(8, 8) == 1)
	assert(division(1000, 7) == 142)

	// Quotient and remainder.
	q, r := hoare(17, 5)
	fmt.println("hoare(17, 5) =", q, r)
	assert(q == 3 && r == 2)
	q, r = hoare(0, 5)
	assert(q == 0 && r == 0)
	q, r = hoare(10, 5)
	assert(q == 2 && r == 0) // exact multiple
	q, r = hoare(7, 1)
	assert(q == 7 && r == 0)
	// The clause on hoare says x == r + y * q and 0 <= r < y, which is what makes it a division.
	q, r = hoare(1000, 7)
	assert(1000 == r + 7 * q && 0 <= r && r < 7)
}
