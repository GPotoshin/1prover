package main

// Translated from the Why3 proof "Mergesort on lists, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/msortList-permut.html

List :: struct {
	v:    int,
	next: ^List,
}

Halves :: struct {
	xs, ys: ^List,
}

/* @Verif
length :: func(l: ^List) -> Nat { 0 if l == nil else 1 + length(l.next) }
occ :: func(x: int, l: ^List) -> int {
	0 if l == nil else occ(x, l.next) + (1 if l.v == x else 0)
}
*/

/* @Verif
ensures forall x: int :: occ(x, l) == occ(x, result.xs) + occ(x, result.ys)
ensures length(l) == length(result.xs) + length(result.ys) && length(result.ys) <= length(result.xs) && length(result.xs) <= length(result.ys) + 1
*/
split :: proc(l: ^List) -> Halves {
	if l == nil do return Halves{}
	if l.next == nil do return Halves{new_clone(List{l.v, nil}), nil}
	rest := split(l.next.next)
	return Halves{new_clone(List{l.v, rest.xs}), new_clone(List{l.next.v, rest.ys})}
}

/* @Verif
ensures forall x: int :: occ(x, result) == occ(x, l1) + occ(x, l2)
*/
merge :: proc(l1, l2: ^List) -> ^List {
	if l1 == nil do return l2
	if l2 == nil do return l1
	if l1.v <= l2.v {
		rest := merge(l1.next, l2)
		return new_clone(List{l1.v, rest})
	}
	rest := merge(l1, l2.next)
	return new_clone(List{l2.v, rest})
}

/* @Verif
ensures forall x: int :: occ(x, result) == occ(x, l)
decreases length(l)
*/
merge_sort :: proc(l: ^List) -> ^List {
	if l == nil || l.next == nil do return l
	halves := split(l)
	xs := merge_sort(halves.xs)
	ys := merge_sort(halves.ys)
	return merge(xs, ys)
}
