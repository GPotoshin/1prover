package euler002

import "core:fmt"

// odin run test/toccata/euler002
main :: proc() {
	// the even Fibonacci numbers are 2, 8, 34, ...
	assert(f(10) == 10) // 2 + 8
	assert(f(1) == 0)
	assert(f(0) == 0)
	assert(f(100) == 44) // 2 + 8 + 34

	// Compare with a one-term walk just before and at each boundary.
	a, b, sum := i128(0), i128(1), i128(0)
	for a <= i128(max(int)) {
		if a % 2 == 0 {
			if a > 0 do assert(f(int(a) - 1) == int(sum))
			sum += a
			assert(f(int(a)) == int(sum))
		}
		a, b = b, a + b
	}
	assert(f(max(int)) == int(sum))

	// the answer the Why3 program checks
	assert(f(4_000_000) == 4613732)

	fmt.println("euler002:", f(4_000_000))
}
