package main

// Translated from the Why3 proof "Insertion sort is stable" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/isort-stable.html

Pair :: struct {
	v:    int,
	attr: int,
}

/* @Verif
stable :: pred(a: []Pair) { forall i in 0..<len(a), j in i..<len(a) :: a[i].v == a[j].v ==> a[i].attr <= a[j].attr }
*/

/* @Verif
requires 0 <= i && i < len(a) && 0 <= j && j < len(a)
ensures is_swapped(old(a), a, i, j)
*/
swap :: proc(a: []Pair, i, j: int) {
	v := a[i]
	a[i] = a[j]
	a[j] = v
}

/* @Verif
requires stable(a)
ensures stable(a) && is_permutation(old(a), a)
ensures forall i in 0..<len(a), j in i..<len(a) :: a[i].v <= a[j].v
*/
insertion_sort_stable :: proc(a: []Pair) {
	for i := 1; i < len(a); i += 1 {
		j := i
		/* @Verif
		invariant forall k1 in 0..=i, k2 in k1..=i :: k1 != j && k2 != j ==> a[k1].v <= a[k2].v
		invariant forall k in j + 1..=i :: a[j].v < a[k].v
		*/
		for j > 0 && a[j - 1].v > a[j].v {
			swap(a, j - 1, j)
			j -= 1
		}
	}
}
