package cf279b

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
ensures forall l in 0..=len(a), r in l..=len(a) :: range_sum(a, l, r) <= Zahl(t) ==> r - l <= result
*/
max_books :: proc(a: []int, t: int) -> int {
	l := 0
	sum := 0
	best := 0
	/* @Verif
	invariant 0 <= l && l <= r && r <= len(a)
	invariant 0 <= best && best <= r
	invariant Zahl(sum) == range_sum(a, l, r)
	invariant 0 <= sum && Zahl(sum) <= Zahl(t) + 10_000
	invariant l == 0 || range_sum(a, l - 1, r) > Zahl(t)
	invariant exists bl in 0..=r, br in bl..=r :: br - bl == best && range_sum(a, bl, br) <= Zahl(t)
	invariant forall bl in 0..=r, br in bl..=r :: range_sum(a, bl, br) <= Zahl(t) ==> br - bl <= best
	decreases len(a) - r
	*/
	for r in 0..<len(a) {
		sum += a[r]
		/* @Verif
		invariant 0 <= l && l <= r + 1
		invariant Zahl(sum) == range_sum(a, l, r + 1)
		invariant 0 <= sum && Zahl(sum) <= Zahl(t) + 10_000
		invariant l == 0 || range_sum(a, l - 1, r + 1) > Zahl(t)
		decreases r + 1 - l
		*/
		for sum > t {
			sum -= a[l]
			l += 1
		}
		if r - l + 1 > best {
			best = r - l + 1
		}
	}
	return best
}
