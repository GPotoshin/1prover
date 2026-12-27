package coincidence_count

/* @Verif
is_increasing :: pred(a: []int) -> bool { forall i in 0..<len(a), j in 0..<i :: a[j] < a[i] }
is_in :: pred(x: int, a: []int) -> bool { exists i in 0..<len(a) :: a[i] == x }
// How many of the elements from i on are in b too. If a is increasing then that is the size of what the two sets have in common.
common :: pred(a, b: []int, i: Zahl) -> Nat { 0 if i >= len(a) else (1 if is_in(a[i], b) else 0) + common(a, b, i + 1) }

none_left :: lemma(a, b: []int, i: Nat) { requires forall k in i..<len(a) :: !is_in(a[k], b) ensures common(a, b, i) == 0 }
*/

// @Verif requires is_increasing(a) && is_increasing(b)
// @Verif ensures result == common(a, b, 0)
coincidence_count :: proc(a, b: []int) -> (result: int) {
	i, j := 0, 0
	// @Verif invariant forall k in i..<len(a), l in 0..<j :: b[l] < a[k]
	for i < len(a) && j < len(b) {
		switch {
		case a[i] < b[j]: i += 1
		case a[i] > b[j]: j += 1
		case:
			i += 1
			j += 1
			result += 1
		}
	}
	return
}
