package insertion_sort

// Insertion sort (Why3 gallery, examples/insertion_sort.mlw).
//
// The Why3 program inserts a[i] into the sorted prefix with a 'hole' (a[j] <- a[j-1] and a j <- v), and its invariants talk
// about the array with one element replaced ('a[j <- v]'). The port uses the swap form, which needs no such notation: the same
// comparisons, the same number of moves, and the same two statements at the end.

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) {
	/* @Verif
	invariant is_sorted(a, 0, i) && is_permutation(old(a), a)
	*/
	for i in 1..<len(a) {
		j := i
		// Insert a[j] where it belongs: the loop above needs its invariants right above the 'for', so this one is after 'j := i'.
		/* @Verif
		invariant 0 <= j && j <= i
		invariant is_sorted(a, 0, j) && is_sorted(a, j, i + 1)
		invariant forall k in 0..<j, l in j + 1..<i + 1 :: a[k] <= a[l]
		invariant is_permutation(old(a), a)
		*/
		for j > 0 && a[j - 1] > a[j] {
			a[j], a[j - 1] = a[j - 1], a[j]
			j -= 1
		}
	}
}
