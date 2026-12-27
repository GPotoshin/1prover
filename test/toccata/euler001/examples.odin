package euler001

import "core:fmt"

// odin run test/toccata/euler001
main :: proc() {
	// multiples of 3 or 5 below 10: 3, 5, 6, 9
	assert(solve(10) == 23)
	assert(by_loop(10) == 23)

	// the answer the Why3 program checks
	assert(solve(1000) == 233168)
	assert(by_loop(1000) == 233168)

	// both agree on a few more
	assert(solve(1) == 0 && by_loop(1) == 0)
	assert(solve(16) == by_loop(16))
	assert(solve(100) == 2318)

	fmt.println("euler001:", solve(1000), by_loop(1000))
}
