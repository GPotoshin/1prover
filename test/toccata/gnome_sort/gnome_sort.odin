package gnome_sort

/* @Verif
greater :: func(a: []int, x: int, n: Zahl) -> Nat { 0 if n <= 0 else greater(a, x, n - 1) + (1 if a[n - 1] > x else 0) }
inversions :: func(a: []int, n: Zahl) -> Nat { 0 if n <= 0 else inversions(a, n - 1) + greater(a, a[n - 1], n - 1) }

// In front of p there is something else after a swap, everywhere else nothing changes.
greater_after_swap :: lemma(a, b: []int, p: Zahl, x: int, n: Zahl) {
	requires 0 < p && p < len(a) && is_swapped(a, b, p - 1, p) && 0 <= n && n <= len(a)
	ensures greater(b, x, n) == greater(a, x, n) + ((1 if a[p] > x else 0) - (1 if a[p - 1] > x else 0) if n == p else 0)
}
fewer_inversions :: lemma(a, b: []int, p, n: Zahl) {
	requires 0 < p && p < len(a) && is_swapped(a, b, p - 1, p) && a[p - 1] > a[p] && 0 <= n && n <= len(a)
	ensures inversions(b, n) == (inversions(a, n) if n < p else inversions(a, p - 1) + greater(a, a[p], p - 1) if n == p else inversions(a, n) - 1)
}

ensures is_sorted(a) && is_permutation(a, old(a))
*/
gnome_sort :: proc(a: []int) {
	i := 0
	// @Verif decreases inversions(a, len(a)), len(a) - i
	for i < len(a) {
		if i == 0 || a[i - 1] <= a[i] do i += 1
		else {
			a[i - 1], a[i] = a[i], a[i - 1]
			i -= 1
		}
	}
}
