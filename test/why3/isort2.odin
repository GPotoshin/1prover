package main

// Translated from the Why3 proof "Insertion sort -- with swap" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/isort2.html

/* @Verif
requires 0 <= i && i < len(a) && 0 <= j && j < len(a)
ensures is_swapped(old(a), a, i, j)
*/
swap :: proc(a: []int, i, j: int) {
	v := a[i]
	a[i] = a[j]
	a[j] = v
}

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) {
	/* @Verif
	*/
	for i := 1; i < len(a); i += 1 {
		j := i
		/* @Verif
		invariant forall k1 in 0..=i, k2 in k1..=i :: k1 != j && k2 != j ==> a[k1] <= a[k2]
		invariant forall k in j + 1..=i :: a[j] < a[k]
		*/
		for j > 0 && a[j - 1] > a[j] {
			swap(a, j - 1, j)
			j -= 1
		}
	}
}
