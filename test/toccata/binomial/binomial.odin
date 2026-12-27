package binomial

/* @Verif
// How many ways are there to choose k things out of n?
comb :: pred(n, k: int) -> Zahl {
	0 if k < 0 || k > n else 1 if k == 0 || k == n else comb(n - 1, k - 1) + comb(n - 1, k)
}
comb_grows :: lemma(n, k: int) { requires 0 <= k && k <= n ensures comb(n, k) >= 1 }
same_from_the_other_end :: lemma(n, k: int) { requires 0 <= k && k <= n ensures comb(n, k) == comb(n, n - k) }
one_more :: lemma(n, k: int) { requires 1 <= k && k <= n ensures k * comb(n, k) == comb(n, k - 1) * (n - k + 1) }
grows_with_both :: lemma(n, k, j: int) {
	requires 0 <= j && j <= k && k <= n
	ensures comb(n - j, k - j) <= comb(n, k)
}
one_more_of_both :: lemma(n, k: int) { requires 1 <= k && k <= n ensures k * comb(n, k) == comb(n - 1, k - 1) * n }
*/

/* @Verif
requires 0 <= k && k <= n && n < 1 << 31 && forall i in 0..=k :: comb(n, i) * n <= max(int)
ensures result == comb(n, k)
*/
choose :: proc(n, k: int) -> int {
	r := 1
	for i in 1..=k {
		// @Verif assert Zahl(r) * (n - i + 1) == i * comb(n, i)
		r = r * (n - i + 1) / i
	}
	return r
}

/* @Verif
requires 0 <= k && k <= n && n < 1 << 31 && comb(n, k) * n <= max(int)
ensures result == comb(n, k)
*/
choose_from_the_bottom :: proc(n, k: int) -> int {
	r := 1
	// @Verif invariant r == comb(n - k + i - 1, i - 1)
	for i in 1..=k {
		// @Verif use grows_with_both(n, k, k - i)
		// @Verif assert Zahl(r) * (n - k + i) == i * comb(n - k + i, i)
		r = r * (n - k + i) / i
	}
	return r
}

// With a row of Pascal's triangle

/* @Verif
requires 0 <= k && k <= n && n < 1 << 31 && forall m in 0..=n, i in 0..=m :: comb(m, i) <= max(int)
ensures result == comb(n, k)
*/
choose_with_row :: proc(n, k: int) -> int {
	row := make([]int, k + 1)
	row[0] = 1
	// @Verif invariant forall j in 0..=k :: row[j] == comb(m - 1, j)
	for m in 1..=n {
		// @Verif invariant forall j in 0..=k :: row[j] == comb(m if j > i else m - 1, j)
		for i := k; i > 0; i -= 1 do row[i] += row[i - 1]
	}
	return row[k]
}
