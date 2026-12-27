package mutual_recursion

import "core:fmt"

// odin run test/toccata/mutual_recursion
main :: proc() {
	// f1 counts the steps of f2, which doubles: 0, 1, 3, 7, 15, 31, 63.
	steps := []int{0, 1, 3, 7, 15, 31, 63}
	for n in 0..<len(steps) do assert(f1(n) == steps[n])
	for n in 1..<len(steps) do assert(f2(n) == 2 * f1(n - 1))

	// f walks down by what m gives back, so it never grows past its argument, and m stays below its own.
	for n in 0..=40 {
		fv, mv := f(n), m(n)
		assert(fv == 1 if n == 0 else (1 <= fv && fv <= n))
		assert(mv == 0 if n == 0 else (0 <= mv && mv < n))
	}
	fmt.println(f(10), m(10), f1(5), f2(5))
	assert(f(10) == 6 && m(10) == 6 && f1(5) == 31 && f2(5) == 30)
}
