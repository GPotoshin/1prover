package leftist_heap

/*
Leftist heaps, Why3 gallery entry `leftist_heap`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/leftist_heap.en.html), modules Size, Occ and
LeftistHeap.

Why3's `type tree 'a = E | N int (tree 'a) 'a (tree 'a)` is a node with the rank that the constructor
stores, its two subtrees and the value; `E` is `nil`. `elt` with an abstract `le` is `int` with `<=`.

The root_minimum lemma carries the heap order down both branches for find_min. The `minimum` function with its axiom `minimum_def` is the `value` of a node, so it
disappears into the field access.
*/

Tree :: struct {
	rank:  int,
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

/* @Verif
size :: pred(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }

occ :: pred(x: Zahl, t: ^Tree) -> Nat {
	0 if t == nil else (1 if x == t.value else 0) + occ(x, t.left) + occ(x, t.right)
}

mem :: pred(x: Zahl, t: ^Tree) -> bool { 0 < occ(x, t) }

// nothing in t is smaller than x
le_root :: pred(x: Zahl, t: ^Tree) -> bool { t == nil || x <= t.value }

is_heap :: pred(t: ^Tree) -> bool {
	t == nil
	|| (le_root(t.value, t.left) && is_heap(t.left) && le_root(t.value, t.right) && is_heap(t.right))
}

is_minimum :: pred(x: Zahl, t: ^Tree) -> bool { mem(x, t) && forall e: Zahl :: mem(e, t) ==> x <= e }

// the rank stored in each node, recomputed from the shape
rank_of :: pred(t: ^Tree) -> Nat { 0 if t == nil else 1 + min(rank_of(t.left), rank_of(t.right)) }

leftist :: pred(t: ^Tree) -> bool {
	t == nil
	|| (t.rank == rank_of(t) && leftist(t.left) && leftist(t.right) && rank_of(t.left) >= rank_of(t.right))
}

root_minimum :: lemma(h: ^Tree, x: Zahl) {
	requires h != nil && is_heap(h) && mem(x, h)
	ensures h.value <= x
	decreases h
}

leftist_heap :: pred(t: ^Tree) -> bool { is_heap(t) && leftist(t) }
*/

// `let empty : t = E` of the Why3 source: the empty heap is `nil`, which is a value and not a
// procedure, so `empty` is documented here rather than declared.

/* @Verif
ensures result == (size(h) == 0)
*/
is_empty :: proc(h: ^Tree) -> (result: bool) {
	return h == nil
}

/* @Verif
requires leftist_heap(h)
ensures result == rank_of(h)
*/
rank :: proc(h: ^Tree) -> (result: int) {
	if h == nil do return 0
	return h.rank
}

// the node whose rank is one more than the smaller of the two ranks, with the taller subtree on the left
/* @Verif
requires leftist_heap(l) && leftist_heap(r)
requires le_root(x, l) && le_root(x, r)
ensures leftist_heap(result)
ensures result != nil && result.value == x
ensures size(result) == 1 + size(l) + size(r)
ensures occ(x, result) == 1 + occ(x, l) + occ(x, r)
ensures forall y: Zahl :: y != x ==> occ(y, result) == occ(y, l) + occ(y, r)
*/
make_n :: proc(x: int, l, r: ^Tree) -> (result: ^Tree) {
	if rank(l) >= rank(r) {
		return new_clone(Tree{rank(r) + 1, l, x, r})
	}
	return new_clone(Tree{rank(l) + 1, r, x, l})
}

/* @Verif
requires leftist_heap(h1) && leftist_heap(h2)
decreases size(h1) + size(h2)
ensures size(result) == size(h1) + size(h2)
ensures h1 == nil ==> result == h2
ensures h2 == nil ==> result == h1
ensures h1 != nil && h2 != nil ==> result != nil && result.value == min(h1.value, h2.value)
ensures forall x: Zahl :: occ(x, result) == occ(x, h1) + occ(x, h2)
ensures leftist_heap(result)
*/
merge :: proc(h1, h2: ^Tree) -> (result: ^Tree) {
	if h1 == nil do return h2
	if h2 == nil do return h1
	if h1.value <= h2.value {
		return make_n(h1.value, h1.left, merge(h1.right, h2))
	}
	return make_n(h2.value, h2.left, merge(h1, h2.right))
}

/* @Verif
requires leftist_heap(h)
ensures leftist_heap(result)
ensures occ(x, result) == occ(x, h) + 1
ensures forall y: Zahl :: y != x ==> occ(y, result) == occ(y, h)
ensures size(result) == size(h) + 1
*/
insert :: proc(x: int, h: ^Tree) -> (result: ^Tree) {
	return merge(new_clone(Tree{1, nil, x, nil}), h)
}

/* @Verif
requires leftist_heap(h) && 0 < size(h)
ensures is_minimum(result, h)
*/
find_min :: proc(h: ^Tree) -> (result: int) {
	// @Verif use forall x: Zahl :: root_minimum(h, x)
	return h.value
}

/* @Verif
requires leftist_heap(h) && 0 < size(h)
ensures occ(h.value, result) == occ(h.value, h) - 1
ensures forall x: Zahl :: x != h.value ==> occ(x, result) == occ(x, h)
ensures size(result) == size(h) - 1
ensures leftist_heap(result)
*/
delete_min :: proc(h: ^Tree) -> (result: ^Tree) {
	return merge(h.left, h.right)
}
