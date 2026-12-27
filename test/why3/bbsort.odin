package main

// Translated from the Why3 proof "Bubble sort as in Sedgewick" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/bbsort.html

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
bubble_sort :: proc(a: []int) {
	/* @Verif
	invariant is_sorted(a, i, len(a))
	invariant forall k in 0..<i, l in i..<len(a) :: a[k] <= a[l]
	*/
	for i := len(a); i >= 2; i -= 1 {
		/* @Verif
		label L1
		invariant forall k in 0..<j - 1 :: a[k] <= a[j - 1]
		invariant is_permutation(at(a, L1), a, 0, i)
		*/
		for j := 1; j < i; j += 1 {
			if a[j - 1] > a[j] {
				t := a[j]
				a[j] = a[j - 1]
				a[j - 1] = t
			}
		}
	}
}
