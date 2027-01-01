package main

// Translated from the Why3 proof "Quicksort with Bentley-Bull trick" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/qsort.html

/* @Verif
div_sub :: pred(a: []int, l, m, u: int) {
	(forall i in l..<m :: a[i] <= a[m]) &&
	(forall j in m + 1..<u :: a[m] <= a[j])
}
*/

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
requires 0 <= lo && 0 <= hi && hi <= len(a)
ensures is_sorted(a, lo, hi) && is_permutation(old(a), a, lo, hi)
*/
quick_sort1 :: proc(a: []int, lo, hi: int) {
	if lo < hi - 1 {
		i := lo + 1
		/* @Verif
		invariant forall k in lo + 1..<i :: a[k] <= a[lo]
		invariant forall k in i..<j :: a[lo] <= a[k]
		*/
		for j := lo + 1; j < hi; j += 1 {
			if a[j] < a[lo] {
				swap(a, i, j)
				i += 1
			}
		}
		swap(a, lo, i - 1)
		quick_sort1(a, lo, i - 1)
		quick_sort1(a, i, hi)
	}
}

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
quick_sort :: proc(a: []int) {
	quick_sort1(a, 0, len(a))
}
