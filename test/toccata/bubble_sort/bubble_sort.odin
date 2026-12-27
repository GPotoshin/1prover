package bubble_sort

// Bubble sort (Why3 gallery, examples/bubble_sort.mlw). The Why3 outer loop goes from length a - 1 downto 1 and the inner one
// from 0 to i - 1, with the invariants about the sorted suffix and about every element of the prefix being at most every
// element of the suffix.

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
bubble_sort :: proc(a: []int) {
	/* @Verif
	invariant is_sorted(a, i + 1, len(a))
	invariant forall k1 in 0..<i + 1 :: forall k2 in i + 1..<len(a) :: a[k1] <= a[k2]
	invariant is_permutation(old(a), a)
	*/
	for i := len(a) - 1; i >= 1; i -= 1 {
		/* @Verif
		invariant forall k in 0..<j + 1 :: a[k] <= a[j]
		invariant is_sorted(a, i + 1, len(a))
		invariant forall k1 in 0..<i + 1 :: forall k2 in i + 1..<len(a) :: a[k1] <= a[k2]
		invariant is_permutation(old(a), a)
		*/
		for j in 0..<i {
			if a[j] > a[j + 1] {
				a[j], a[j + 1] = a[j + 1], a[j]
			}
		}
	}
}
