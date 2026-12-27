package checking_a_large_routine

// odin run test/toccata/checking_a_large_routine
// The routine and the routine with for loops, checked against n! computed with multiplications, up to 20! (21! no longer
// fits into an int), as in the Why3 main.

// n! with multiplications, for the runtime checks only
factorial :: proc(n: int) -> int {
	r := 1
	for i in 2..=n do r *= i
	return r
}

main :: proc() {
	for n in 0..=20 { // 21! no longer fits into an int
		assert(routine(n) == factorial(n))
		assert(routine2(n) == factorial(n))
	}
	// Edge cases: for n = 0 both loops are empty, and 0! = 1! = 1.
	assert(routine(0) == 1 && routine2(0) == 1)
	assert(routine(1) == 1 && routine2(1) == 1)
	assert(routine(20) == 2_432_902_008_176_640_000)
	assert(routine2(20) == 2_432_902_008_176_640_000)
}
