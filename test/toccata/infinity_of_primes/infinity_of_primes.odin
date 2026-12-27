package infinity_of_primes

// Infinity of primes (Why3 gallery, examples/infinity_of_primes.mlw). prime_factor returns a prime that divides n, and
// infinity_of_primes keeps multiplying by one more than the running product: every prime it finds that way divides the
// new product, and n of them are there at the end.
//
// The Why3 version keeps an fset of primes and shows its cardinal is n. Odin has no such set, and what the proof needs
// from it is only that n different primes are produced in a row, so the primes come out in an array of length n.
// Why3's ints are unbounded, Odin's are not: x = x * (x + 1) passes max(int) from the seventh prime on, so n is
// bounded in the contract.

/* @Verif
divides :: pred(d, n: Zahl) -> bool { d > 0 && exists k: Zahl :: n == d * k }

prime :: pred(p: Zahl) -> bool { p >= 2 && forall d in 2..<p :: !divides(d, p) }
*/

/* @Verif
requires 2 <= n && n <= 1_000_000_000
ensures prime(result) && divides(result, n)
*/
prime_factor :: proc(n: int) -> int {
	/* @Verif
	invariant forall d in 2..<p :: !divides(d, n)
	*/
	for p in 2 ..< n + 1 {
		if n % p == 0 do return p
	}
	return n
}

/* @Verif
requires 0 <= n && n <= 6
ensures len(result) == n
ensures forall k in 0..<n :: prime(result[k])
*/
infinity_of_primes :: proc(n: int) -> []int {
	s := make([]int, n)
	x := 1
	/* @Verif
	invariant x >= 1
	invariant forall k in 0..<i :: prime(s[k])
	invariant forall k in 0..<i :: divides(s[k], x)
	*/
	for i in 0 ..< n {
		p := prime_factor(x + 1)
		x = x * (x + 1)
		s[i] = p
	}
	return s
}
