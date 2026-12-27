package vstte12_two_way_sort

// VSTTE 2012, problem 1: sorting an array of booleans, using swaps only. False comes first, so the array is sorted when no
// False stands after a True. The Why3 original walks i from the left and j from the right and swaps the two wrong ends; the
// two counters meet, and the array is sorted.

/* @Verif
le :: pred(x, y: bool) -> bool { x == false || y == true }
sorted :: pred(a: []bool) -> bool { forall i1 in 0..<len(a), i2 in i1..<len(a) :: le(a[i1], a[i2]) }
*/

/* @Verif
ensures sorted(a) && is_permutation(old(a), a)
*/
two_way_sort :: proc(a: []bool) {
	i, j := 0, len(a) - 1
	/* @Verif
	invariant 0 <= i && j < len(a)
	invariant forall k in 0..<i :: a[k] == false
	invariant forall k in j + 1..<len(a) :: a[k] == true
	invariant is_permutation(old(a), a)
	decreases j - i
	*/
	for i < j {
		if !a[i] {
			i += 1
		} else if a[j] {
			j -= 1
		} else {
			a[i], a[j] = a[j], a[i]
			i += 1
			j -= 1
		}
	}
}
