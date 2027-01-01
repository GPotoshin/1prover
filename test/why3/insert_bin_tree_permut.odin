package main

// Translated from the Why3 proof "Insertion in sorted binary tree, permutation" by Jean-Jacques Lévy and Chen Ran:
// https://pauillac.inria.fr/~levy/why3/sorting/insertBinTree-permut.html

Tree :: struct {
	left:  ^Tree,
	v:     int,
	right: ^Tree,
}

/* @Verif
num_occ :: func(x: int, t: ^Tree) -> int {
	0 if t == nil else (1 if x == t.v else 0) + num_occ(x, t.left) + num_occ(x, t.right)
}
*/

/* @Verif
ensures forall x: int :: num_occ(x, result) == (1 + num_occ(x, t) if x == v else num_occ(x, t))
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
