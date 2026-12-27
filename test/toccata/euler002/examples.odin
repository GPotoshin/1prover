package euler002

import "core:fmt"

// odin run test/toccata/euler002
main :: proc() {
	// the even Fibonacci numbers are 2, 8, 34, ...
	assert(f(10) == 10) // 2 + 8
	assert(f(1) == 0)
	assert(f(0) == 0)
	assert(f(100) == 44) // 2 + 8 + 34

	// the answer the Why3 program checks
	assert(f(4_000_000) == 4613732)

	fmt.println("euler002:", f(4_000_000))
}
