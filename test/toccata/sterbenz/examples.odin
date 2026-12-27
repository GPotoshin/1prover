package sterbenz

import "core:fmt"

// Sterbenz: if two floats are within a factor of two of each other, their difference has no
// rounding error at all. The run checks the difference against the same one worked out exactly.
// odin run test/toccata/sterbenz
main :: proc() {
	for pair in ([][2]f32{{1.0, 0.75}, {3.0, 2.0}, {1.5, 1.25}, {0.1, 0.0625}, {1.0, 2.0}}) {
		x, y := pair[0], pair[1]
		// what the clause asks for: y / 2 <= x <= 2 * y
		assert(f64(y) / 2 <= f64(x) && f64(x) <= 2 * f64(y))
		got := difference(x, y)
		// f64 holds both of them exactly, so this is the difference without any rounding
		want := f64(x) - f64(y)
		fmt.println(x, "-", y, "=", got)
		assert(f64(got) == want)
	}

	// and it is negative when the first one is the smaller, also without rounding
	assert(difference(0.75, 1.0) == -0.25)
	assert(difference(1.0, 1.0) == 0)
}
