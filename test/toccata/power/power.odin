package power

/* @Verif
power :: pred(x, n: Zahl) -> Zahl { 1 if n <= 0 else x * power(x, n - 1) }
fits :: pred(x, n: Zahl) -> bool { forall k in 0..=n :: abs(power(x, k)) <= max(int) }

of_sum :: lemma(x: Zahl, n, m: Nat) { ensures power(x, n + m) == power(x, n) * power(x, m) }
of_square :: lemma(x: Zahl, n: Nat) { ensures power(x * x, n) == power(x, 2 * n) }
*/

// @Verif requires 0 <= n && fits(x, n)
// @Verif ensures result == power(x, n)
fast_exp :: proc(x, n: int) -> int {
	if n == 0 do return 1
	r := fast_exp(x, n / 2)
	// @Verif use of_sum(x, n / 2, n / 2)
	return r * r if n % 2 == 0 else r * r * x
}

// @Verif requires 0 <= n && fits(x, n) && forall k in 0..=n :: abs(power(x, k) * acc) <= max(int)
// @Verif ensures result == power(x, n) * acc
fast_exp_with :: proc(x, n, acc: int) -> int {
	if n == 0 do return acc
	// @Verif assert power(x, 1) == x && power(x, 2) == Zahl(x) * x
	// @Verif assert forall k in 0..<n :: power(x, k) * (Zahl(x) * acc) == power(x, k + 1) * acc
	if n % 2 == 0 do return fast_exp_with(x * x, n / 2, acc)
	return fast_exp_with(x, n - 1, x * acc)
}

// @Verif requires 0 <= n && fits(x, 2 * n)
// @Verif ensures result == power(x, n)
fast_exp_by_loop :: proc(x, n: int) -> int {
	r, p, e := 1, x, n
	// @Verif ghost q := 1
	// @Verif invariant q >= 1 && q * e <= n && p == power(x, q) && r == power(x, n - q * e)
	for e > 0 {
		// @Verif assert q <= n
		// @Verif use of_sum(x, q, q)
		// @Verif use of_sum(x, n - q * e, q)
		if e % 2 == 1 do r *= p
		p *= p
		e /= 2
		// @Verif ghost q *= 2
	}
	return r
}
