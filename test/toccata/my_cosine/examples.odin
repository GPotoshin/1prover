package my_cosine

import "core:fmt"
import "core:math"

// The cosine of a small number by 1 - x^2/2, which has two errors in it: that polynomial isn't the
// cosine, and the answer is rounded three times. The clause says the answer is within 2^-23 of the
// cosine for numbers up to 1/32, and the run checks exactly that.
// odin run test/toccata/my_cosine
main :: proc() {
	near :: proc(x: f32) -> bool {
		return abs(f64(my_cosine(x)) - math.cos(f64(x))) <= 1.0 / (1 << 23)
	}

	assert(my_cosine(0) == 1) // the middle is exact
	for x in ([]f32{1.0 / 32.0, -1.0 / 32.0, 1.0 / 64.0, 0.01, -0.03}) do assert(near(x))
	fmt.println(my_cosine(1.0 / 32.0), my_cosine(0.01))
	assert(my_cosine(1.0 / 32.0) < 1 && my_cosine(1.0 / 32.0) > 0.999)

	// outside of that range the bound is gone, which is why the clause stops at 1/32: at 1/2 the
	// polynomial is 0.875 and the cosine is about 0.8776
	fmt.println(my_cosine(0.5), math.cos(0.5))
	assert(abs(f64(my_cosine(0.5)) - math.cos(0.5)) > 1.0 / (1 << 23))
}
