package checking_a_large_routine

/*
'Checking a large routine', Alan Mathison Turing, 1949, one of the earliest proofs of a program.
The routine computes n! using only additions, with two nested loops. Translated from WhyML:
https://github.com/kit-ty-kate/why3/blob/master/examples/checking_a_large_routine.mlw
Gallery: https://toccata.gitlabpages.inria.fr/toccata/gallery/checking_a_large_routine.en.html
*/

/* @Verif
// n! as an exact number, so that nothing in the clauses overflows
fact :: pred(n: Zahl) -> Nat { 1 if n <= 0 else n * fact(n - 1) }
*/

// Turing's routine with while loops, as in his flowchart. The inner loop multiplies u by r + 1
// by adding v = r! to it r times, so that only additions are needed.
// @Verif requires 0 <= n && fact(Zahl(n)) <= max(int)
// @Verif ensures result == fact(n)
routine :: proc(n: int) -> int {
	r, u := 0, 1
	// @Verif invariant 0 <= r && r <= n && u == fact(r)
	for r < n {
		s, v := 1, u
		// @Verif invariant 1 <= s && s <= r + 1 && u == s * fact(r)
		for s <= r {
			u += v
			s += 1
		}
		r += 1
	}
	return u
}

// The same routine with for loops.
// @Verif requires 0 <= n && fact(Zahl(n)) <= max(int)
// @Verif ensures result == fact(n)
routine2 :: proc(n: int) -> int {
	u := 1
	for r in 0..<n {
		v := u
		for _ in 1..=r {
			u += v
		}
	}
	return u
}

// n! with multiplications, for the runtime checks only
factorial :: proc(n: int) -> int {
	r := 1
	for i in 2..=n do r *= i
	return r
}

// odin run playground/mistral/toccata-next/checking_a_large_routine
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
