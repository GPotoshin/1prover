package min_max

// Minimum and maximum of an array of integers, four ways. The two ends are the first element, then every value is looked at
// once, then two at a time, then the range is cut in halves.

/* @Verif
is_min :: pred(m: int, a: []int, lo, hi: int) -> bool {
	0 <= lo && hi <= len(a) && (exists i in lo..<hi :: a[i] == m) && forall i in lo..<hi :: m <= a[i]
}
is_max :: pred(m: int, a: []int, lo, hi: int) -> bool {
	0 <= lo && hi <= len(a) && (exists i in lo..<hi :: a[i] == m) && forall i in lo..<hi :: m >= a[i]
}
*/

// @Verif requires 1 <= len(a)
// @Verif ensures is_min(small, a, 0, len(a)) && is_max(big, a, 0, len(a))
min_max :: proc(a: []int) -> (small, big: int) {
	small, big = a[0], a[0]
	// @Verif invariant is_min(small, a, 0, i) && is_max(big, a, 0, i)
	for i := 1; i < len(a); i += 1 {
		if a[i] < small do small = a[i]
		if a[i] > big do big = a[i]
	}
	return
}

// Two at a time, which saves a quarter of the comparisons. The range is looked at in pairs, so the parity of the index is
// kept fixed, and the last pair is inside the array because the end of the range has the same parity.

/* @Verif
same_parity :: lemma(n, i: int) { requires i < n && (n - i) % 2 == 0 ensures i + 1 < n }
*/

// @Verif requires 1 <= len(a)
// @Verif ensures is_min(small, a, 0, len(a)) && is_max(big, a, 0, len(a))
better_min_max :: proc(a: []int) -> (small, big: int) {
	n := len(a)
	small, big = a[0], a[0]
	i := 1
	if n % 2 == 0 {
		i = 2
		if a[0] < a[1] do big = a[1]
		else do small = a[1]
	}
	/* @Verif
	invariant (n - i) % 2 == 0
	invariant is_min(small, a, 0, i) && is_max(big, a, 0, i)
	*/
	for i < n {
		x, y := a[i], a[i + 1]
		if x > y do x, y = y, x
		if x < small do small = x
		if y > big do big = y
		i += 2
	}
	return
}

// Halving the range: both halves give their minimum and maximum, and the answer is the smaller of the minimums and the
// bigger of the maximums.

/* @Verif
decreases hi - lo
requires 0 <= lo && lo < hi && hi <= len(a)
ensures is_min(x, a, lo, hi) && is_max(y, a, lo, hi)
*/
divide_and_conquer :: proc(a: []int, lo, hi: int) -> (x, y: int) {
	if hi - lo == 1 do return a[lo], a[lo]
	if hi - lo == 2 {
		if a[lo] < a[lo + 1] do return a[lo], a[lo + 1]
		return a[lo + 1], a[lo]
	}
	mid := lo + (hi - lo) / 2
	x1, y1 := divide_and_conquer(a, lo, mid)
	x2, y2 := divide_and_conquer(a, mid, hi)
	return (x1 if x1 < x2 else x2), (y1 if y1 > y2 else y2)
}

// @Verif requires 1 <= len(a)
// @Verif ensures is_min(small, a, 0, len(a)) && is_max(big, a, 0, len(a))
similar_min_max :: proc(a: []int) -> (small, big: int) {
	return divide_and_conquer(a, 0, len(a))
}
