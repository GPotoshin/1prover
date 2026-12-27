package selection_sort

// Selection sort (Why3 gallery, examples/selection_sort.mlw). The original carries the position of the minimum of the
// unsorted suffix in a reference and swaps it to the front; both loops are `for` loops there, so they are here.

/* @Verif
requires 0 <= i && i < len(a) && 0 <= j && j < len(a)
ensures a[i] == old(a[j]) && a[j] == old(a[i])
ensures forall k in 0..<len(a) :: k != i && k != j ==> a[k] == old(a[k])
ensures is_swapped(a, old(a), i, j)
ensures is_permutation(old(a), a)
*/
swap :: proc(a: []int, i, j: int) {
	v := a[i]
	a[i] = a[j]
	a[j] = v
}

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
selection_sort :: proc(a: []int) {
	/* @Verif
	invariant is_sorted(a, 0, i)
	invariant forall k1 in 0..<i, k2 in i..<len(a) :: a[k1] <= a[k2]
	invariant is_permutation(old(a), a)
	*/
	for i := 0; i < len(a); i += 1 {
		lowest := i

		/* @Verif
		invariant i <= lowest && lowest < j
		invariant forall k in i..<j :: a[lowest] <= a[k]
		invariant is_permutation(old(a), a)
		*/
		for j := i + 1; j < len(a); j += 1 {
			if a[j] < a[lowest] {
				lowest = j
			}
		}

		if lowest != i {
			swap(a, lowest, i)
		}
	}
}

// The first test of the original, `let a = make 3 0 in a[0] <- 7; a[1] <- 3; a[2] <- 1`. The array is the caller's, so
// that nothing made here is handed back as a slice.
/* @Verif
requires len(a) == 3
ensures is_sorted(a) && a[0] == 1 && a[1] == 3 && a[2] == 7
*/
test1 :: proc(a: []int) {
	a[0], a[1], a[2] = 7, 3, 1
	selection_sort(a)
}

// The second test of the original: 53 91 17 -5 413 42 69 6.
/* @Verif
requires len(a) == 8
ensures is_sorted(a) && a[0] == -5 && a[7] == 413
*/
test2 :: proc(a: []int) {
	a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7] = 53, 91, 17, -5, 413, 42, 69, 6
	selection_sort(a)
}
