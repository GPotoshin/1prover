package sieve

// Sieve of Eratosthenes (Why3 gallery, examples/sieve.mlw). Every number starts marked; each prime i strikes out its
// multiples from i*i on, and the numbers left marked at the end are the primes. The original's `no_factor_lt` is `is_prime`
// once the outer index has reached n, which is what the contract says.

/* @Verif
is_prime :: pred(x: int) -> bool { x > 1 && forall k in 2..<x :: x % k != 0 }
*/

/* @Verif
requires 1 < n && n <= 1_000_000
ensures len(result) == n
ensures forall i in 2..<n :: result[i] ==> is_prime(i)
ensures forall i in 2..<n :: is_prime(i) ==> result[i]
*/
sieve :: proc(n: int) -> []bool {
	// the original makes the array full of true, then clears 0 and 1
	t := make([]bool, n)
	for i := 0; i < n; i += 1 {
		t[i] = true
	}
	t[0] = false
	t[1] = false

	i := 2
	/* @Verif
	invariant 1 < i && i <= n
	invariant forall j in 2..<i :: t[j] ==> is_prime(j)
	decreases n - i
	*/
	for i < n {
		if t[i] {
			s := i * i
			/* @Verif
			invariant i * i <= s
			invariant (s - i * i) % i == 0
			invariant i <= s
			decreases n - s
			*/
			for s < n {
				t[s] = false
				s += i
			}
		}
		i += 1
	}
	return t
}

// The `incr` of the original, kept because it is its own procedure there: it bumps a counter held in a cell of one.
/* @Verif
requires len(c) == 1
ensures c[0] == old(c[0]) + 1
*/
incr :: proc(c: []int) {
	c[0] += 1
}
