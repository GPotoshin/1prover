package relabel

// Tree relabelling (Why3 gallery, examples/relabel.mlw): given a tree with values at its leaves, build a tree of the same
// shape whose leaves carry distinct integers.
//
// Why3's `type tree 'a = Leaf 'a | Node (tree 'a) (tree 'a)` has values at the leaves only, so here a node with no children
// is a leaf and `value` is read only there. `labels` (the list of the leaves, left to right) is not built as a list; the
// preds below say the same things about the tree directly.
//
// The original keeps its counter in `val r : ref int`, a global reference. odin-prover has no mutable global that the code can
// read (`^int` "isn't supported", and a ghost variable in the code "isn't supported" either), so the counter is threaded
// through the recursion: `next` is `old !r` and `after` is `!r`.

Tree :: struct($T: typeid) {
	left:  ^Tree(T),
	right: ^Tree(T),
	value: T,
}

/* @Verif
is_leaf :: pred(t: ^Tree($T)) -> bool { t != nil && t.left == nil && t.right == nil }
// Why3's `Leaf x | Node l r`: a tree is a leaf, or has two real subtrees. That is the type's invariant, so it is a requires.
is_tree :: pred(t: ^Tree($T)) -> bool {
	t != nil && (is_leaf(t) || (t.left != nil && t.right != nil && is_tree(t.left) && is_tree(t.right)))
}
// the number of leaves, which is `length (labels t)` in the original
leaves :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else (1 if is_leaf(t) else leaves(t.left) + leaves(t.right)) }
// `same_shape t1 t2`: they are both leaves, or both nodes with children of the same shape
same_shape :: pred(t1: ^Tree($T), t2: ^Tree($U)) -> bool {
	(t1 == nil && t2 == nil) ||
	(is_leaf(t1) && is_leaf(t2)) ||
	(t1 != nil && t2 != nil && t1.left != nil && t2.left != nil && t1.right != nil && t2.right != nil &&
	 same_shape(t1.left, t2.left) && same_shape(t1.right, t2.right))
}
// `mem x (labels t)`
has_value :: pred(t: ^Tree($T), x: $T) -> bool { t != nil && (x == t.value && is_leaf(t) || has_value(t.left, x) || has_value(t.right, x)) }
// the two halves really are smaller, which is what `variant { t }` gives the original for free
leaves_split :: lemma(t: ^Tree($T)) {
	requires is_tree(t) && !is_leaf(t)
	ensures leaves(t.left) < leaves(t) && leaves(t.right) < leaves(t)
}
// the leaves in t are pairwise different, which is `distinct (labels result)`
distinct_leaves :: pred(t: ^Tree($T)) -> bool {
	t == nil ||
	(is_leaf(t) ||
	 (distinct_leaves(t.left) && distinct_leaves(t.right) &&
	  forall x: $T :: has_value(t.left, x) ==> !has_value(t.right, x)))
}
*/

// The original's `let fresh () ensures { !r = old !r + 1 /\ result = !r }` is the two lines of the body of relabel below.
// @Verif requires is_leaf(t)
// @Verif requires -1_000_000_000 <= next && next < 1_000_000_000
// @Verif ensures same_shape(t, result)
// @Verif ensures leaves(result) == 1
// @Verif ensures distinct_leaves(result)
// @Verif ensures forall x: int :: has_value(result, x) ==> (next < x && x <= after)
// @Verif ensures after == next + 1
relabel_leaf :: proc(t: ^Tree(int), next: int) -> (result: ^Tree(int), after: int) {
	after = next + 1
	result = new_clone(Tree(int){nil, nil, after})
	return
}

// @Verif ensures same_shape(t, result)
// @Verif ensures leaves(result) == leaves(t)
// @Verif ensures distinct_leaves(result)
// @Verif ensures forall x: int :: has_value(result, x) ==> (next < x && x <= after)
// @Verif ensures after == next + leaves(t)
// @Verif requires is_tree(t) && -1_000_000_000 <= next && next + leaves(t) <= 1_000_000_000
// @Verif decreases leaves(t)
relabel :: proc(t: ^Tree(int), next: int) -> (result: ^Tree(int), after: int) {
	if t.left == nil && t.right == nil {
		return relabel_leaf(t, next)
	}
	// @Verif assert leaves(t.left) < leaves(t) && leaves(t.right) < leaves(t)
	left, mid := relabel(t.left, next)
	right, last := relabel(t.right, mid)
	return new_clone(Tree(int){left, right, 0}), last
}
