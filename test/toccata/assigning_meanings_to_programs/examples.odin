package assigning_meanings_to_programs

import "core:fmt"

// odin run test/toccata/assigning_meanings_to_programs
// The Why3 main: the sum a[1] + ... + a[n] with a[0] a dummy that is never read, and division as quotient and remainder.

main :: proc() {
	// The sum reads a[1] to a[n]; a[0] is a dummy that is never read.
	a := [?]int{100, 3, 1, 4, 1, 5}
	assert(sum(a[:], 5) == 14) // 3 + 1 + 4 + 1 + 5
	assert(sum(a[:], 1) == 3)
	assert(sum(a[:], 0) == 0) // no element is read
	b := [?]int{7}
	assert(sum(b[:], 0) == 0) // n = 0 is allowed even for a short array

	// Division: quotient and remainder.
	q, r := division(17, 5)
	assert(q == 3 && r == 2)
	q, r = division(0, 5)
	assert(q == 0 && r == 0) // x = 0
	q, r = division(3, 5)
	assert(q == 0 && r == 3) // x < y
	q, r = division(10, 5)
	assert(q == 2 && r == 0) // exact multiple
	q, r = division(7, 1)
	assert(q == 7 && r == 0) // y = 1
	q, r = division(100, 7)
	assert(q == 14 && r == 2 && 100 == q * 7 + r)

	fmt.println("assigning_meanings_to_programs: all assertions hold")
}
