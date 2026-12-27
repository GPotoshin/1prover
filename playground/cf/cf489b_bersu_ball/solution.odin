package cf489b

/* @Verif
requires len(a) <= 100 && len(b) <= 100
requires is_sorted(a) && is_sorted(b)
requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 100
requires forall k in 0..<len(b) :: 1 <= b[k] && b[k] <= 100
ensures 0 <= result && result <= len(a) && result <= len(b)
*/
bersu_ball :: proc(a, b: []int) -> int {
	i := 0
	j := 0
	pairs := 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant 0 <= j && j <= len(b)
	invariant 0 <= pairs && pairs <= i && pairs <= j
	decreases len(a) - i + len(b) - j
	*/
	for i < len(a) && j < len(b) {
		diff := a[i] - b[j]
		if -1 <= diff && diff <= 1 {
			pairs += 1
			i += 1
			j += 1
		} else if a[i] < b[j] {
			i += 1
		} else {
			j += 1
		}
	}
	return pairs
}
