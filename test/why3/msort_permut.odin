package main

// Translated from the Why3 proof "Merge sort as in Sedgewick, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/msort-permut.html

/* @Verif
same_sub :: pred(a, b: []int, l, u: int) { forall i in l..<u :: a[i] == b[i] }
*/

/* @Verif
requires is_disjoint(a, b)
requires len(a) == len(b) && 0 <= lo && 0 <= hi && hi <= len(a)
ensures is_permutation(old(a), a, lo, hi)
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
		invariant same_sub(b, a, lo, m)
		invariant forall v: int :: count_equal(b, v, m, j) == count_equal(a, v, m + hi - j, hi)
		*/
		for j := m; j < hi; j += 1 {
			b[j] = a[m + hi - 1 - j]
		}
		/* @Verif
		assert forall v: int :: count_equal(b, v, lo, m) == count_equal(a, v, lo, m)
		*/

		i, j := lo, hi
		/* @Verif
		label L4
		invariant k == i + hi - j
		invariant forall v: int :: count_equal(a, v, lo, k) == count_equal(b, v, lo, i) + count_equal(b, v, j, hi)
		invariant same_sub(at(a, L4), a, 0, lo) && same_sub(at(a, L4), a, hi, len(a))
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
		/* @Verif
		assert is_permutation(at(a, L4), a, lo, hi)
		*/
	}
}

/* @Verif
ensures is_permutation(old(a), a)
*/
merge_sort :: proc(a: []int) {
	b := make([]int, len(a))
	defer delete(b)
	merge_sort1(a, b, 0, len(a))
}
