package main

// Translated from the Why3 proof "Merge sort as in Sedgewick" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/msort.html

/* @Verif
descending_sub :: pred(a: []int, l, u: int) { forall i in l..<u, j in i..<u :: a[j] <= a[i] }
same_sub :: pred(a, b: []int, l, u: int) { forall i in l..<u :: a[i] == b[i] }
modified_inside :: pred(a, b: []int, l, u: int) { same_sub(a, b, 0, l) && same_sub(a, b, u, len(a)) }
*/

/* @Verif
requires is_disjoint(a, b)
requires len(a) == len(b) && 0 <= lo && 0 <= hi && hi <= len(a)
ensures is_sorted(a, lo, hi) && modified_inside(old(a), a, lo, hi)
*/
merge_sort1 :: proc(a, b: []int, lo, hi: int) {
	if hi - lo > 1 { // lo + 1 can overflow
		m := lo + (hi - lo) / 2 // (lo + hi) / 2 can overflow
		merge_sort1(a, b, lo, m)
		merge_sort1(a, b, m, hi)

		/* @Verif
		*/
		for i := lo; i < m; i += 1 {
			b[i] = a[i]
		}

		// the other half is copied backwards
		/* @Verif
		invariant same_sub(a, b, lo, m)
		*/
		for j := m; j < hi; j += 1 {
			b[j] = a[m + hi - 1 - j]
		}

		i, j := lo, hi
		/* @Verif
		invariant k == i + hi - j
		invariant forall k1 in lo..<k, k2 in i..<j :: a[k1] <= b[k2]
		*/
		for k := lo; k < hi; k += 1 {
			if b[i] < b[j - 1] {
				a[k] = b[i]
				i += 1
			} else {
				j -= 1
				a[k] = b[j]
			}
		}
	}
}

/* @Verif
ensures is_sorted(a)
*/
merge_sort :: proc(a: []int) {
	b := make([]int, len(a))
	defer delete(b)
	merge_sort1(a, b, 0, len(a))
}
