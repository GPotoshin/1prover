package vstte10_max_sum

// VSTTE'10 competition, problem 1: the maximum and the sum of an array of non-negative integers
// (Why3 gallery, examples/vstte10_max_sum.mlw, module MaxAndSum2).
//
// The Why3 program walks the array once, keeping 's = sum a 0 i' and the predicate 'is_max a 0 i m' as invariants,
// and proves the two conclusions together: the exact sum, the exact maximum, and 's <= i * m'.

/* @Verif
sum_of :: pred(a: []int, lo, hi: Zahl) -> Zahl {
	decreases hi - lo
	0 if hi <= lo else sum_of(a, lo, hi - 1) + a[hi - 1]
}

// m is the maximum of a[lo..hi), or 0 where that range is empty
is_max :: pred(a: []int, lo, hi, m: Zahl) -> bool {
	(forall k in lo..<hi :: a[k] <= m) && ((hi <= lo && m == 0) || (lo < hi && exists k in lo..<hi :: m == a[k]))
}
*/

/* @Verif
requires n == len(a)
requires forall i in 0..<n :: a[i] >= 0
// For nonnegative inputs every prefix fits if and only if the total fits.
requires forall k in 0..=n :: sum_of(a, 0, k) <= max(int)
ensures result.s == sum_of(a, 0, n) && is_max(a, 0, n, result.m) && result.s <= Zahl(n) * result.m
*/
max_sum :: proc(a: []int, n: int) -> (s: int, m: int) {
	/* @Verif
	invariant s == sum_of(a, 0, i)
	invariant is_max(a, 0, i, m)
	invariant 0 <= s && s <= Zahl(i) * m
	*/
	for i in 0..<n {
		if m < a[i] do m = a[i]
		// @Verif assert sum_of(a, 0, i + 1) == Zahl(s) + a[i] && sum_of(a, 0, i + 1) <= max(int)
		s += a[i]
	}
	return
}
