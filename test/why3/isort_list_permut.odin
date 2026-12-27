package main

// Translated from the Why3 proof "Insertion sort in lists, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/isortList-permut.html

List :: struct {
	v:    int,
	next: ^List,
}

/* @Verif
sorted :: pred(l: ^List) {
	l == nil || l.next == nil || (l.v <= l.next.v && sorted(l.next))
}
occ :: pred(x: int, l: ^List) -> int {
	0 if l == nil else occ(x, l.next) + (1 if l.v == x else 0)
}
*/

// The last clause isn't in the original, which has a lemma about sorted lists instead.
/* @Verif
requires sorted(l)
ensures sorted(result)
ensures forall e: int :: occ(e, result) == occ(e, l) + (1 if e == x else 0)
ensures result != nil && (result.v == x || (l != nil && result.v == l.v))
*/
insert :: proc(x: int, l: ^List) -> ^List {
	if l == nil || x <= l.v do return new_clone(List{x, l})
	rest := insert(x, l.next)
	return new_clone(List{l.v, rest})
}

/* @Verif
ensures sorted(result) && forall x: int :: occ(x, result) == occ(x, l)
*/
insertion_sort :: proc(l: ^List) -> ^List {
	if l == nil do return nil
	rest := insertion_sort(l.next)
	return insert(l.v, rest)
}
