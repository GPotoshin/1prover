package power

/* @Verif
power :: func(x, n: Zahl) -> Zahl { 1 if n <= 0 else x * power(x, n - 1) }
fits :: pred(x, n: Zahl) -> bool { forall k in 0..=n :: abs(power(x, k)) <= max(int) }

halve :: lemma(q, e: Zahl) {
	requires q >= 1 && e > 0
	ensures (2 * q) * (e / 2) == q * e - (q if e % 2 == 1 else 0)
}

factor_bound :: lemma(q, e: Nat) { requires 1 <= e ensures q <= q * e }
of_sum :: lemma(x: Zahl, n, m: Nat) { ensures power(x, n + m) == power(x, n) * power(x, m) }
of_square :: lemma(x: Zahl, n: Nat) { ensures power(x * x, n) == power(x, 2 * n) }
*/

// @Verif requires 0 <= n && fits(x, n)
// @Verif ensures result == power(x, n)
fast_exp :: proc(x, n: int) -> int {
	if n == 0 do return 1
	half := n / 2
	r := fast_exp(x, half)
	// @Verif use of_sum(x, half, half)
	// @Verif assert 2 * half <= n && abs(power(x, 2 * half)) <= max(int)
	square := r * r
	if n % 2 == 0 do return square
	// @Verif assert n - 1 == 2 * half && power(x, n) == Zahl(square) * x
	return square * x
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

// @Verif requires 0 <= n && fits(x, 2 * Zahl(n))
// @Verif ensures result == power(x, n)
fast_exp_by_loop :: proc(x, n: int) -> int {
	r, p, e := 1, x, n
	// @Verif ghost q := Zahl(1)
	// @Verif invariant 0 <= e && e <= n && q >= 1 && q * e <= n && p == power(x, q) && r == power(x, n - q * e)
	for e > 0 {
		// @Verif use factor_bound(q, e)
		// @Verif use halve(q, e)
		// @Verif assert abs(power(x, 2 * q)) <= max(int)
		// @Verif use of_sum(x, q, q)
		// @Verif use of_sum(x, n - q * e, q)
		if e % 2 == 1 {
			// @Verif assert abs(power(x, n - q * e + q)) <= max(int)
			r *= p
		}
		p *= p
		e /= 2
		// @Verif ghost q *= 2
	}
	return r
}
