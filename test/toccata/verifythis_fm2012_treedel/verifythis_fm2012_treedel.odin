package verifythis_fm2012_treedel

/*
Removing the smallest node of a binary search tree, from the Toccata gallery (Why3), VerifyThis FM 2012, 90 minutes:
`verifythis_fm2012_treedel.mlw`.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_treedel.en.html

The task is the C procedure `search_tree_delete_min`: walk down the left spine of a non-empty binary search tree to its
smallest node, cut that node out, and hand back the (possibly new) root together with the smallest key.

Why3 has no pointer data structures, so its source models the heap as a `map loc node`, a global `ref memory`, and
accessor procedures `get_left`, `get_right`, `get_data`, `set_left`. Odin has real pointers, so the tree is `^Node` here
and the accessors are the fields themselves. Why3's ghost argument `it: tree loc`, its ghost zipper `zipper 'a` and the
whole `inorder`/`distinct`/`extend` argument belong to that model; the port replaces them by `count_key`, which counts how
often a key occurs in the real tree, and states removal with it.
*/

Node :: struct {
	left, right: ^Node,
	data:        int,
}

/* @Verif
// A binary search tree: every key in the left subtree is below the node's key, every key in the right one above it,
// and both subtrees are search trees too.
bst :: pred(t: ^Node, lo, hi: Zahl) -> bool {
	t == nil || (lo < t.data && t.data < hi && bst(t.left, lo, t.data) && bst(t.right, t.data, hi))
}

// How often the key k occurs in the tree.
count_key :: pred(t: ^Node, k: Zahl) -> Zahl {
	0 if t == nil else count_key(t.left, k) + count_key(t.right, k) + (1 if t.data == k else 0)
}

// The smallest key of a non-empty tree, which is the leftmost one.
min_key :: pred(t: ^Node) -> Zahl { t.data if t.left == nil else min_key(t.left) }
*/

/* @Verif
// Why3's `search_tree_delete_min`. Why3 returns `(t', m)` with the ghost tree updated; here the two results are the new
// root and the key that was taken out.
requires t != nil
requires bst(t, min(int), max(int))
ensures bst(tt, min(int), max(int))
ensures m == min_key(old(t))
ensures count_key(tt, m) == count_key(old(t), m) - 1
ensures forall k in 0..<m :: count_key(tt, k) == 0 && count_key(old(t), k) == 0
*/
search_tree_delete_min :: proc(t: ^Node) -> (tt: ^Node, m: int) {
	p := t.left
	if p == nil {
		// The root is the smallest node: its right subtree takes its place.
		m = t.data
		tt = t.right
		return
	}
	pp := t
	tt = p.left
	/* @Verif
	invariant pp != nil && pp.left == p
	invariant p != nil && p.left == tt
	decreases 1
	*/
	for tt != nil {
		pp = p
		p = tt
		tt = p.left
	}
	m = p.data
	tt = p.right
	pp.left = tt
	tt = t
	return
}
