package word_common_factor

/* @Verif
power :: func(w: string, n: Zahl) -> string { "" if n <= 0 else w + power(w, n - 1) }

power_of_sum :: lemma(w: string, n, m: Nat) { ensures power(w, n + m) == power(w, n) + power(w, m) }
*/

// Two words that give the same in both orders are powers of the same word.
// @Verif requires a + b == b + a
// @Verif ensures 0 <= n && n <= len(a) && 0 <= m && m <= len(b) && a == power(w, n) && b == power(w, m)
common_factor :: proc(a, b: string) -> (w: string, n, m: int) {
	switch {
	case len(a) == 0: return b, 0, min(len(b), 1)
	case len(b) == 0: return a, 1, 0
	case len(a) > len(b):
		w, m, n = common_factor(b, a)
		return
	}
	w, n, m = common_factor(a, b[len(a):])
	// @Verif use power_of_sum(w, n, m)
	return w, n, n + m
}
