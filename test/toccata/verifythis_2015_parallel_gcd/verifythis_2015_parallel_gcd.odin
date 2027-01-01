package verifythis_2015_parallel_gcd

// VerifyThis 2015, problem 2: the parallel GCD (Why3 gallery, examples/verifythis_2015_parallel_gcd.mlw).
//
// Two threads both subtract the smaller from the larger until they are equal. The original's module ParallelGCD has
//     while !a <> !b do
//       if any bool then (if !a > !b then a := !a - !b else ())
//       else            (if !b > !a then b := !b - !a else ())
// where `any bool` is a nondeterministic choice between the two threads. The loop below takes both steps in one round,
// which is a refinement of any interleaving of them: neither step can happen unless the other's guard still holds.
//
// The `Interleaving` module of the same file models one thread step with a program counter and a fair scheduler; that is
// concurrency 1prover has no vocabulary for, so it is described in FRICTIONS.md instead.

/* @Verif
divides :: pred(d, u: Zahl) -> bool { d != 0 && u % d == 0 }
// gcd is not in 1prover's vocabulary, so it is the recursion Euclid's algorithm is: gcd a b = a when b is 0
gcd :: func(a, b: Nat) -> Nat { decreases b  a if b == 0 else gcd(b, a % b) }
gcd_sub :: lemma(a, b: Nat) { requires a >= b ensures gcd(a, b) == gcd(a - b, b) }
gcd_sym :: lemma(a, b: Nat) { ensures gcd(a, b) == gcd(b, a) }
*/

// @Verif requires 0 < a0 && 0 < b0 && a0 <= 1_000_000_000 && b0 <= 1_000_000_000
// @Verif ensures result == gcd(a0, b0)
parallel_gcd :: proc(a0, b0: int) -> int {
	a, b := a0, b0
	/* @Verif
	invariant 0 < a && a <= a0 && 0 < b && b <= b0
	invariant gcd(a, b) == gcd(a0, b0)
	decreases a + b
	*/
	for a != b {
		if a > b {
			// @Verif use gcd_sub(a, b)
			a -= b
		}
		if b > a {
			// @Verif use gcd_sym(a, b)
			// @Verif use gcd_sub(b, a)
			// @Verif use gcd_sym(b - a, a)
			b -= a
		}
	}
	return a
}
