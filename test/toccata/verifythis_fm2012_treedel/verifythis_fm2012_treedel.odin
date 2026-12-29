package verifythis_fm2012_treedel

/*
Removing the smallest node of a binary search tree, from the Toccata gallery (Why3), VerifyThis FM 2012, 90 minutes:
`verifythis_fm2012_treedel.mlw`.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_treedel.en.html

The task is the C procedure `search_tree_delete_min`: walk down the left spine of a non-empty binary search tree to its
smallest node, cut that node out, and hand back the (possibly new) root together with the smallest key.

A ghost in-order enumeration associates each address with its subtree interval [lo, hi).
The two child intervals partition that interval around the key. Each is strictly shorter,
so this certificate describes a finite tree even though heap pointers in general can cycle.
Deleting the minimum clips all the intervals to [1, n) and replaces the single link to node 0.
*/

Node :: struct {
	left, right: ^Node `verif:"heap"`,
	data:        int,
}

/* @Verif
ghost nodes: map[int]^Node
ghost lo: map[int]Zahl
ghost hi: map[int]Zahl
ghost left_at: map[int]Zahl
ghost right_at: map[int]Zahl
ghost n: Nat
ghost top: Nat

// A nil child represents an empty interval. Otherwise the child sits
// at its own in-order index in the interval it covers.
covers :: pred(t: ^Node, k, a, b, start: Zahl, nodes: map[int]^Node, lo, hi: map[int]Zahl) -> bool {
	(t == nil if a == b else
	 (a <= k && k < b && t == nodes[k] && t != nil && max(lo[k], start) == a && hi[k] == b))
}

bst :: pred(t: ^Node, root, start, n: Zahl, nodes: map[int]^Node, lo, hi, left_at, right_at: map[int]Zahl) -> bool {
	covers(t, root, start, n, start, nodes, lo, hi) &&
	(forall i in start..<n :: nodes[i] != nil && start <= max(lo[i], start) && max(lo[i], start) <= i && i < hi[i] && hi[i] <= n &&
		covers(nodes[i].left, left_at[i], max(lo[i], start), i, start, nodes, lo, hi) &&
		covers(nodes[i].right, right_at[i], i + 1, hi[i], start, nodes, lo, hi)) &&
	(forall i in start..<n, j in start..<i :: nodes[j].data < nodes[i].data)
}
*/

/* @Verif
requires t != nil && 0 < n && bst(t, top, 0, n, nodes, lo, hi, left_at, right_at)
ensures m == old(nodes[0].data)
ensures forall i in 1..<n :: nodes[i] != nodes[0] && nodes[i].data == old(nodes[i].data) && m < nodes[i].data
ensures bst(tt, (right_at[0] if top == 0 else top), 1, n, nodes, lo, hi, left_at[hi[0] := right_at[0]], right_at)
ensures forall v: ^Node :: v != nil && (top == 0 || v != nodes[hi[0]]) ==> v.left == old(v.left)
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
	// @Verif ghost pos := left_at[top]
	tt = p.left
	/* @Verif
	invariant pp != nil && pp.left == p
	invariant p != nil && p.left == tt
	invariant 0 <= pos && pos < top && p == nodes[pos] && lo[pos] <= 0
	invariant hi[pos] <= top && pp == nodes[hi[pos]] && left_at[hi[pos]] == pos
	decreases pos
	*/
	for tt != nil {
		pp = p
		p = tt
		// @Verif ghost pos = left_at[pos]
		tt = p.left
	}
	m = p.data
	tt = p.right
	pp.left = tt
	tt = t
	return
}
