package main

// Translated from the Why3 proof "Insertion sort as in Sedgewick, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/isort-permut.html

/* @Verif
ensures is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) {
	for i := 1; i < len(a); i += 1 {
		// @Verif label L1
		v := a[i]
		j := i
		/* @Verif
		invariant is_permutation(at(a, L1), with_element(a, j, v))
		*/
		for j > 0 && a[j - 1] > v {
			// @Verif label L2
			a[j] = a[j - 1]
			// @Verif assert is_swapped(with_element(at(a, L2), j, v), with_element(a, j - 1, v), j - 1, j)
			j -= 1
		}
		a[j] = v
	}
}
