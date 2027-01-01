package primitive_recursion

/*
Question 7: Willans' formula for the n-th prime, 1 + the sum over i in 1..2^n of ⌊(n / c(i))^(1/n)⌋, where c(i) is the sum over j in 1..i of ⌊cos²(((j - 1)! + 1) / j · π)⌋.

cos² is only 1 at the multiples of π, so the inner summand asks if j divides (j - 1)! + 1. Here it is written as that question. The formula rests on
two theorems that aren't proved here, and they stand in the requires: Wilson's, and that the n-th prime is at most 2^n.
*/

/* @Verif
is_wilsons :: pred(j: Nat) -> bool { divides(j, factorial(j - 1) + 1) }
wilsons_theorem :: pred() -> bool { forall j: Nat :: j >= 1 ==> is_wilsons(j) == (j == 1 || is_prime(j)) }

// The half of it that is easy: a factor of j that is smaller than j divides (j - 1)!, and so not the number after it.
half_of_wilsons :: lemma(j: Nat) {
	requires j >= 2 && is_wilsons(j)
	ensures is_prime(j)
	use factor_is_first(2, j)
	use first_factor_is_prime(j)
	use divides_further(factor_from(2, j), j, factorial(j - 1) + 1)
	proof {
		if factor_from(2, j) < j {
			use divides_factorial(factor_from(2, j), j - 1)
			use divides_difference(factor_from(2, j), factorial(j - 1))
		}
	}
}

count :: func(i: Nat) -> Nat { 0 if i == 0 else count(i - 1) + truth(is_wilsons(i)) }
primes_up_to :: func(i: Nat) -> Nat { 0 if i == 0 else primes_up_to(i - 1) + truth(is_prime(i)) }
one_isnt_prime :: lemma() { ensures !is_prime(1) }
wilsons_at :: lemma(i: Nat) { requires wilsons_theorem() && i >= 1 ensures is_wilsons(i) == (i == 1 || is_prime(i)) use multiple_divides(factorial(i - 1) + 1, 1) }
count_is_right :: lemma(i: Nat) {
	requires wilsons_theorem() && i >= 1
	ensures count(i) == primes_up_to(i) + 1
	decreases i
	proof {
		use wilsons_at(i)
		use one_isnt_prime()
		assert count(i) == count(i - 1) + truth(is_wilsons(i))
		assert primes_up_to(i) == primes_up_to(i - 1) + truth(is_prime(i))
		if i > 1 { use count_is_right(i - 1) }
		if i == 1 { assert count(0) == 0 && primes_up_to(0) == 0 }
	}
}
count_grows :: lemma(i, j: Nat) { requires i <= j decreases j ensures primes_up_to(i) <= primes_up_to(j) }

// k is the n-th root of n / c, rounded down: it is the largest one with k^n <= n / c. 2^n is more than n, so k is 0 or 1.
power_is_larger :: lemma(n: Nat) { ensures power(2, n) > n }
power_grows :: lemma(a, b, n: Nat) { requires a <= b ensures power(a, n) <= power(b, n) }
power_of_1 :: lemma(n: Nat) { ensures power(1, n) == 1 }
is_root :: pred(k, n, c: Nat) -> bool { power(k, n) * c <= n && n < power(k + 1, n) * c }
root_is_small :: lemma(k, n, c: Nat) {
	requires n >= 1 && c >= 1 && is_root(k, n, c)
	ensures k == truth(c <= n)
	use power_is_larger(n)
	use power_of_1(n)
	proof { if k >= 2 { use power_grows(2, k, n) assert power(k, n) * c >= power(k, n) } }
}

willans :: func(n, m: Nat) -> Nat { 1 if m == 0 else willans(n, m - 1) + truth(count(m) <= n) }
willans_is_right :: lemma(n, p, m: Nat) {
	requires wilsons_theorem() && n >= 1 && is_prime(p) && primes_up_to(p) == n
	ensures willans(n, m) == (m + 1 if m < p else p)
	decreases m
	proof {
		if m > 0 {
			use willans_is_right(n, p, m - 1)
			use count_is_right(m)
			if m < p { use count_grows(m, p - 1) }
			if m >= p { use count_grows(p, m) }
		}
	}
}
formula_is_right :: lemma(n, p: Nat) {
	requires wilsons_theorem() && n >= 1 && is_prime(p) && primes_up_to(p) == n && p <= power(2, n)
	ensures willans(n, power(2, n)) == p
	use willans_is_right(n, p, power(2, n))
}
*/
