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
		x := a[i]
		y := a[i + 1]
		if x < y {
			x, y = y, x
		}
		j := i - 1
		/* @Verif
		invariant -1 <= j && j < i
		*/
		for j >= 0 && a[j] > x {
			a[j + 2] = a[j]
			j -= 1
		}
		a[j + 2] = x
		/* @Verif
		invariant -1 <= j && j < i
		*/
		for j >= 0 && a[j] > y {
			a[j + 1] = a[j]
			j -= 1
		}
		a[j + 1] = y
		i += 2
	}
	if i == len(a) - 1 {
		y := a[i]
		j := i - 1
		/* @Verif
		invariant -1 <= j && j < len(a) - 1
		*/
		for j >= 0 && a[j] > y {
			a[j + 1] = a[j]
			j -= 1
		}
		a[j + 1] = y
	}
}
