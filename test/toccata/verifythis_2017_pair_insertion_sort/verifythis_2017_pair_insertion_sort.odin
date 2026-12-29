package verifythis_2017_pair_insertion_sort

// VerifyThis 2017, challenge 1: pair insertion sort (Why3 gallery, examples/verifythis_2017_pair_insertion_sort.mlw).
// Every step takes the next two elements, puts the larger one (x) in front of the smaller one (y) and inserts both
// into the sorted prefix by shifting. An odd last element is inserted on its own at the end.

/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
pair_insertion_sort :: proc(a: []int) {
	i := 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant is_sorted(a, 0, i)
	invariant is_permutation(old(a), a)
	*/
	for i < len(a) - 1 {
		// Keep the two pending keys in the array, so every move is a permutation.
		if a[i] > a[i + 1] {
			a[i], a[i + 1] = a[i + 1], a[i]
		}
		x := a[i + 1]
		y := a[i]
		j := i - 1
		/* @Verif
		invariant -1 <= j && j < i
		invariant is_sorted(a, 0, j + 1)
		invariant is_sorted(a, j + 3, i + 2)
		invariant forall p in j + 3..<i + 2 :: x < a[p]
		invariant forall p in 0..<j + 1, q in j + 3..<i + 2 :: a[p] <= a[q]
		invariant is_permutation(old(a), a)
		invariant a[j + 1] == y && a[j + 2] == x
		decreases j + 1
		*/
		for j >= 0 && a[j] > x {
			a[j + 2], a[j + 1] = a[j + 1], a[j + 2]
			a[j + 2], a[j] = a[j], a[j + 2]
			j -= 1
		}
		/* @Verif
		invariant -1 <= j && j < i
		invariant is_sorted(a, 0, j + 1)
		invariant is_sorted(a, j + 2, i + 2)
		invariant forall p in j + 2..<i + 2 :: y <= a[p]
		invariant forall p in 0..<j + 1, q in j + 2..<i + 2 :: a[p] <= a[q]
		invariant is_permutation(old(a), a)
		invariant a[j + 1] == y
		decreases j + 1
		*/
		for j >= 0 && a[j] > y {
			a[j + 1], a[j] = a[j], a[j + 1]
			j -= 1
		}
		i += 2
	}
	if i == len(a) - 1 {
		y := a[i]
		j := i - 1
		/* @Verif
		invariant -1 <= j && j < len(a) - 1
		invariant is_sorted(a, 0, j + 1)
		invariant is_sorted(a, j + 2, len(a))
		invariant forall p in j + 2..<len(a) :: y <= a[p]
		invariant forall p in 0..<j + 1, q in j + 2..<len(a) :: a[p] <= a[q]
		invariant is_permutation(old(a), a)
		invariant a[j + 1] == y
		decreases j + 1
		*/
		for j >= 0 && a[j] > y {
			a[j + 1], a[j] = a[j], a[j + 1]
			j -= 1
		}
	}
}
