package main

// Translated from the Why3 proof "Bubble sort as in Sedgewick, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/bbsort-permut.html

/* @Verif
sorted_sub :: pred(a: []int, l, u: int) { forall i in l..<u, j in i..<u :: a[i] <= a[j] }
sorted :: pred(a: []int) { sorted_sub(a, 0, len(a)) }
*/

/* @Verif
ensures is_permutation(old(a), a) && sorted(a)
*/
bubble_sort :: proc(a: []int) {
	for i := len(a); i >= 2; i -= 1 {
		for j := 1; j < i; j += 1 {
			if a[j - 1] > a[j] {
				t := a[j]
				a[j] = a[j - 1]
				a[j - 1] = t
			}
		}
	}
}
