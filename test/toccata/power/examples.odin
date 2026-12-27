package power

import "core:fmt"

// x to the n by squaring, three ways: a recursion, a recursion that carries an accumulator along,
// and a loop. The run checks all three against the power multiplied out one x at a time.
// odin run test/toccata/power
main :: proc() {
	// the slow way, which is what the three have to come to
	slow :: proc(x, n: int) -> int {
		result := 1
		for _ in 0 ..< n do result *= x
		return result
	}

	for x in ([]int{0, 1, 2, 3, 7, -5}) {
		for n in 0 ..= 10 {
			want := slow(x, n)
			assert(fast_exp(x, n) == want)
			assert(fast_exp_by_loop(x, n) == want)
			assert(fast_exp_with(x, n, 1) == want)
			// the accumulator multiplies the answer, as the clause of fast_exp_with says
			assert(fast_exp_with(x, n, 3) == 3 * want)
		}
	}
	fmt.println(fast_exp(3, 4), fast_exp(2, 10), fast_exp_by_loop(7, 5), fast_exp(-5, 3))
	assert(fast_exp(3, 4) == 81 && fast_exp(2, 10) == 1024)
	assert(fast_exp_by_loop(7, 5) == 16807 && fast_exp_with(7, 5, 2) == 2 * 16807)
	assert(fast_exp(-5, 3) == -125 && fast_exp(0, 0) == 1 && fast_exp(7, 0) == 1)
}
