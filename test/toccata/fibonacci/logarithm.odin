package fibonacci

// (1 1; 1 0) to the power of n is (fib(n + 1) fib(n); fib(n) fib(n - 1)), and half of the power is enough for all of it.

/* @Verif
before :: pred(n: Zahl) -> Nat { 1 if n == 0 else fib(n - 1) }
of_sum :: lemma(n, m: Nat) { ensures fib(n + m + 1) == fib(n + 1) * fib(m + 1) + fib(n) * fib(m) }
*/

// @Verif requires 0 <= n && fib(Zahl(n) + 1) <= max(int)
// @Verif ensures a == before(n) && b == fib(n)
fast :: proc(n: int) -> (a, b: int) {
	if n == 0 do return 1, 0
	a, b = fast(n / 2)
	c := a + b
	// @Verif use of_sum(n / 2 - 1, n / 2)
	// @Verif use of_sum(n / 2 - 1, n / 2 - 1)
	if n % 2 == 0 do return a * a + b * b, b * (a + c)
	return b * (a + c), c * c + b * b
}

/* @Verif
bigger_than_square :: lemma(n: Zahl) { assert fib(13) == 233 && fib(14) == 377 requires n > 12 ensures fib(n) > n * n }
square :: lemma(n: Nat) { assert n > 12 ==> fib(n) > n * n ensures (fib(n) == n * n) == (n == 0 || n == 1 || n == 12) }

// For all numbers: fib(n) = fib(n + 2) - fib(n + 1) below 0
fib_of_all :: pred(n: Zahl) -> Zahl {
	decreases abs(n) + int(n < 0)
	fib_of_all(n + 2) - fib_of_all(n + 1) if n < 0 else n if n <= 1 else fib_of_all(n - 2) + fib_of_all(n - 1)
}
is_fib :: lemma(n: Nat) { ensures fib_of_all(-n) == (fib_of_all(n) if n % 2 == 1 else -fib_of_all(n)) }
*/
