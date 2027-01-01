package foveoos11_challenge2

// FoVeOOS 2011 verification competition, challenge 2 (Why3 gallery, examples/foveoos11_challenge2.mlw): the greatest
// value in a tree of numbers. The Why3 program matches on the shape of the node (Empty, a leaf, one side empty, both
// sides there) and takes the maximum over the values it finds; the port keeps those four cases.

Tree :: struct {
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }

mem :: pred(x: int, t: ^Tree) -> bool { t != nil && (x == t.value || mem(x, t.left) || mem(x, t.right)) }

size_nonneg :: lemma(t: ^Tree) { ensures size(t) >= 0 }
*/

/* @Verif
requires t != nil
ensures mem(result, t) && forall x: int :: mem(x, t) ==> x <= result
decreases size(t)
*/
maximum :: proc(t: ^Tree) -> int {
	// Why3: | Empty -> absurd, which the contract rules out.
	if t == nil do return 0
	if t.left == nil && t.right == nil do return t.value
	if t.left == nil do return max(maximum(t.right), t.value)
	if t.right == nil do return max(maximum(t.left), t.value)
	return max(maximum(t.left), max(t.value, maximum(t.right)))
}
