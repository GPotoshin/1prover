package largest_prime_factor

/*
Largest prime factor, Why3 gallery entry `largest_prime_factor`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/largest_prime_factor.en.html), module PrimeFactor.

Euler problem 3: the largest prime factor of 600851475143 is 6857.

Why3 uses the theories number.Divisibility, number.Prime and number.Coprime. odin-prover has no arithmetic
library, so `divides`, `prime` and `coprime` are preds here, each the textbook definition and nothing
else.

The one real change: Why3's integers are unbounded and Odin's are not, so `d * d > n` needs `n` small
enough that `d * d` cannot wrap. `requires n <= 3037000499` is that, and it is why `solve` — the Euler
number itself, 6e11 — lives in examples.odin and not here.
*/

/* @Verif
divides :: pred(d: Zahl, n: Zahl) -> bool { exists k: Zahl :: n == d * k }
prime :: pred(p: Zahl) -> bool { 2 <= p && forall d in 2..<p :: !divides(d, p) }
coprime :: pred(a, b: Zahl) -> bool {
	forall d: Zahl :: divides(d, a) && divides(d, b) ==> d == 1 || d == -1
}
*/

// The smallest divisor of n that is at least d, which is n itself when n is prime. Why3 proves the
// first branch with an assertion about `u = div n i`; odin-prover gets the same statement as `use`-free
// bounds below.
/* @Verif
requires 2 <= n && n <= 1000000000
requires 2 <= d && d <= n
requires forall i in 2..<d :: !divides(i, n)
decreases n - d
ensures d <= result && result <= n
ensures divides(result, n)
ensures forall i in 2..<result :: !divides(i, n)
*/
smallest_divisor :: proc(d, n: int) -> (result: int) {
	if d * d > n {
		return n
	} else if d >= 2 && n % d == 0 {
		return d
	}
	return smallest_divisor(d + 1, n)
}

// Divide the number by its smallest prime factor until only a prime is left, and keep the last one.
/* @Verif
requires 2 <= n && n <= 1000000000
ensures prime(factor)
ensures divides(factor, n)
ensures forall i in factor + 1..=n :: !(prime(i) && divides(i, n))
*/
largest_prime_factor :: proc(n: int) -> (factor: int) {
	d := smallest_divisor(2, n)
	factor = d
	target := n / d
	/* @Verif
	invariant 1 <= target && target <= n
	invariant 2 <= factor && factor <= n
	invariant divides(factor, n)
	invariant prime(factor)
	invariant forall i: Zahl :: divides(i, target) && i >= 2 ==> i >= factor && divides(i, n)
	invariant forall i: Zahl :: prime(i) && divides(i, n) && i > factor ==> divides(i, target)
	decreases target
	*/
	for target >= 2 {
		d2 := smallest_divisor(factor, target)
		factor = d2
		target = target / d2
	}
	return factor
}
