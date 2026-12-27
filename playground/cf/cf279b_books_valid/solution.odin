package cf279b_valid

/* @Verif
range_sum :: pred(a: []int, l: int, r: int) -> Zahl {
	0 if l >= r else Zahl(a[r - 1]) + range_sum(a, l, r - 1)
}
*/

/* @Verif
requires len(a) <= 100_000
requires 1 <= t && t <= 1_000_000_000
requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 10_000
ensures 0 <= result && result <= len(a)
ensures exists l in 0..=len(a), r in l..=len(a) :: r - l == result && range_sum(a, l, r) <= Zahl(t)
*/
max_books_valid :: proc(a: []int, t: int) -> int {
	l := 0
	sum := 0
	best := 0
	best_l := 0
	best_r := 0
	/* @Verif
	invariant 0 <= l && l <= r && r <= len(a)
	invariant 0 <= best_l && best_l <= best_r && best_r <= r
	invariant best == best_r - best_l
	invariant range_sum(a, best_l, best_r) <= Zahl(t)
	invariant Zahl(sum) == range_sum(a, l, r)
	invariant 0 <= sum && Zahl(sum) <= Zahl(t) + 10_000
	decreases len(a) - r
	*/
	for r in 0..<len(a) {
		sum += a[r]
		/* @Verif
		invariant 0 <= l && l <= r + 1
		invariant Zahl(sum) == range_sum(a, l, r + 1)
		invariant 0 <= sum && Zahl(sum) <= Zahl(t) + 10_000
		decreases r + 1 - l
		*/
		for sum > t {
			sum -= a[l]
			l += 1
		}
		if r - l + 1 > best {
			best = r - l + 1
			best_l = l
			best_r = r + 1
		}
	}
	return best
}
