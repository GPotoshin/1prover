package main

// Translated from the Why3 proof "Insertion sort as in Sedgewick" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/isort.html

/* @Verif
ensures is_sorted(a) // and isort_permut.odin says that nothing is lost
*/
insertion_sort :: proc(a: []int) {
	/* @Verif
	*/
	for i := 1; i < len(a); i += 1 {
		v := a[i]
		j := i
		/* @Verif
		invariant forall k1 in 0..=i, k2 in k1..=i :: k1 != j && k2 != j ==> a[k1] <= a[k2]
		invariant forall k in j + 1..=i :: v < a[k]
		*/
		for j > 0 && a[j - 1] > v {
			a[j] = a[j - 1]
			j -= 1
		}
		a[j] = v
	}
}
