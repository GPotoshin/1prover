package cf433b

/* @Verif
range_sum :: pred(a: []int, l: int, r: int) -> Zahl {
	0 if l >= r else Zahl(a[r - 1]) + range_sum(a, l, r - 1)
}
*/

/* @Verif
requires len(v) <= 100_000
requires forall k in 0..<len(v) :: 1 <= v[k] && v[k] <= 1_000_000_000
ensures len(result) == len(v) + 1
ensures result[0] == 0
ensures forall i in 0..=len(v) :: Zahl(result[i]) == range_sum(v, 0, i)
ensures forall l in 0..=len(v), r in l..=len(v) :: Zahl(result[r] - result[l]) == range_sum(v, l, r)
*/
build_prefix_sums :: proc(v: []int) -> []int {
	pref := make([]int, len(v) + 1)
	pref[0] = 0
	/* @Verif
	invariant 0 <= i && i <= len(v)
	invariant pref[0] == 0
	invariant forall k in 0..=i :: Zahl(pref[k]) == range_sum(v, 0, k)
	invariant 0 <= pref[i] && Zahl(pref[i]) <= Zahl(i) * 1_000_000_000
	decreases len(v) - i
	*/
	for i in 0..<len(v) {
		pref[i + 1] = pref[i] + v[i]
	}
	return pref
}
