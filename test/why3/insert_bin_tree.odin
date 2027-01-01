package main

// Translated from the Why3 proof "Insertion in sorted binary tree" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/insertBinTree.html

Tree :: struct {
	left:  ^Tree,
	v:     int,
	right: ^Tree,
}

/* @Verif
memt :: pred(t: ^Tree, k: int) {
	t != nil && (k == t.v || memt(t.left, k) || memt(t.right, k))
}
leq_tree :: pred(x: int, t: ^Tree) { forall k: int :: memt(t, k) ==> k <= x }
geq_tree :: pred(x: int, t: ^Tree) { forall k: int :: memt(t, k) ==> x <= k }
sorted :: pred(t: ^Tree) {
	t == nil || (sorted(t.left) && sorted(t.right) && leq_tree(t.v, t.left) && geq_tree(t.v, t.right))
}
*/

/* @Verif
requires sorted(t)
ensures sorted(result)
ensures forall x: int :: memt(result, x) == (memt(t, x) || x == v)
*/
add :: proc(t: ^Tree, v: int) -> ^Tree {
	if t == nil do return new_clone(Tree{nil, v, nil})
	if v <= t.v {
		left := add(t.left, v)
		return new_clone(Tree{left, t.v, t.right})
	}
	right := add(t.right, v)
	return new_clone(Tree{t.left, t.v, right})
}
