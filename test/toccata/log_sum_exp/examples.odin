package log_sum_exp

import "core:fmt"
import "core:math"

// How exact a log-sum-exp is: ln(e^x1 + ... + e^xn) for numbers that are too large to be written
// down as e^x themselves. The clauses say how far the answers are from the exact formula, so the
// run compares them with the same sums worked out in f64.
// odin run test/toccata/log_sum_exp
main :: proc() {
	close :: proc(got, want: f64) -> bool {
		return abs(got - want) <= 1e-12 * max(abs(want), 1)
	}

	assert(sum_of([]f64{1, 2, 3}) == 6 && sum_of([]f64{}) == 0)
	assert(close(sum_of_exp([]f64{0, 0, 0}), 3)) // e^0 is 1, three times

	// two numbers at 0: ln(1 + 1), and at 700 the one that e^700 alone would not hold
	fmt.println(log_sum_exp([]f64{0, 0}), log_sum_exp([]f64{700, 700}))
	assert(close(log_sum_exp([]f64{0, 0}), math.ln(2.0)))
	assert(close(log_sum_exp([]f64{700, 700}), 700 + math.ln(2.0)))

	// a Gaussian in the middle of another point is 1, and one apart is e^(-1/2)
	assert(gaussian(0, 0, 0) == 1)
	assert(close(gaussian(0, 1, 0), math.exp(-0.5)))

	// the density at 0 of the points 0 and 1, and its logarithm in base 2
	points := []f64{0, 1}
	fmt.println(density(0, points, 0), log_density(0, points, 0))
	assert(close(density(0, points, 0), 1 + math.exp(-0.5)))
	assert(close(log_density(0, points, 0), math.log2(1 + math.exp(-0.5))))

	// and the sum of the log densities of all of them
	fmt.println(slse(points, 0))
	assert(close(slse(points, 0), log_density(0, points, 0) + log_density(1, points, 0)))
}
