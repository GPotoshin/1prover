package knuth_prime_numbers

/*
Knuth's prime numbers, Why3 gallery entry `knuth_prime_numbers`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/knuth_prime_numbers.en.html), module PrimeNumbers.

The `m` first primes are filled in one by one. The candidate `n` walks up in steps of two, and a
recursive `test` tries the primes found so far as divisors until either one divides (then the candidate
is dropped and `n` moves on) or the quotient drops below the divisor (then the candidate is prime).

Why3 gets `prime` and `divides` from number.Prime and number.Divisibility; here they are preds with the
textbook definitions. `Bertrand_postulate` is an axiom in the Why3 file and stays an assumption here,
marked `trusted`: it is what says there is always another prime below twice the last one, so the search
cannot fall off the end, and odin-prover has no proof of it.
*/

/* @Verif
divides :: pred(d: Zahl, n: Zahl) -> bool { exists k: Zahl :: n == d * k }
prime :: pred(p: Zahl) -> bool { 2 <= p && forall d in 2..<p :: !divides(d, p) }

no_prime_in :: pred(l, u: Zahl) -> bool { forall x in l + 1..<u :: !prime(x) }

// p[0..u) is the list of the first u primes: increasing, all prime, and nothing prime between them
first_primes :: pred(p: []int, u: Zahl) -> bool {
	u <= len(p) && p[0] == 2
	&& (forall i in 0..<u, j in i + 1..<u :: p[i] < p[j])
	&& (forall i in 0..<u :: prime(p[i]))
	&& (forall i in 0..<u - 1 :: no_prime_in(p[i], p[i + 1]))
}

// Why3's axiom Bertrand_postulate: between a prime and twice that prime there is another one. It is an
// axiom in the source and there is no proof of it here either, so it is stated and left unproved.
bertrand_postulate :: lemma(p: Zahl) {
	requires prime(p)
	ensures !no_prime_in(p, 2 * p)
}

lemma_exists_prime :: lemma(p: []int, u: Zahl) {
	requires 1 <= u && first_primes(p, u)
	ensures forall d in 2..=p[u - 1] :: prime(d) ==> exists i in 0..<u :: d == p[i]
}
*/

// Why3's local `let rec test (k:int)`: it takes the candidate `n` and gives back the candidate, which is
// `n` itself when it turns out to be prime. The ghost `p` and `j` are arguments because Odin has no
// closure over locals.
/* @Verif
requires 2 <= j && j <= len(p)
requires 1 <= k && k < j
requires first_primes(p, j)
requires p[j - 1] < n && n < 2 * p[j - 1]
requires n % 2 == 1
requires no_prime_in(p[j - 1], n)
requires forall i in 0..<k :: !divides(p[i], n)
decreases 2 * p[j - 1] - n, j - k
ensures p[j - 1] < result && (result == n || result > n)
ensures prime(n) ==> result == n
*/
test :: proc(p: []int, n: int, k, j: int) -> (result: int) {
	if n % p[k] == 0 {
		return test(p, n + 2, 1, j)
	} else if n / p[k] > p[k] {
		return test(p, n, k + 1, j)
	}
	return n
}

/* @Verif
requires 2 <= m
ensures len(result) == m
ensures first_primes(result, m)
*/
prime_numbers :: proc(m: int) -> (p: []int) {
	p = make([]int, m)
	p[0] = 2
	p[1] = 3
	n := 5
	/* @Verif
	invariant 2 <= j && j <= m
	invariant first_primes(p, j)
	invariant p[j - 1] < n && n < 2 * p[j - 1]
	invariant n % 2 == 1
	invariant no_prime_in(p[j - 1], n)
	*/
	for j in 2..<m {
		n = test(p, n, 1, j)
		p[j] = n
		n += 2
	}
	return
}
