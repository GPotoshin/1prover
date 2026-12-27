package pairing_heap_bin

/*
Pairing heaps over a binary tree, translated from the Why3 gallery, entry "pairing_heap_bin":
https://toccata.gitlabpages.inria.fr/toccata/gallery/pairing_heap_bin.en.html

The same heaps as in `pairing_heap`, and another representation: Why3 writes them with `bintree.Tree`, where the left side of
a node in the tree of children is that node's own children and the right side its next siblings. In Odin those two sides are
the fields `child` and `next`, so the heap is one node whose `child` holds all the children of its value, chained through
`next`, and every node of that chain holds its own children in `child` in the same way.

Nothing is ever changed: an operation builds new nodes and leaves the ones it was given alone, so an old heap stays what it
was. Why3's `heap = E | T elt (tree elt)` is a pointer with nil for `E`, and its `T x r` is a root whose children are `r` and
which has no sibling, which is the `h.next == nil` in `heap` here. `size` and `occ` of the modules Size and Occ are `size` and
`count`, and `heap_tree` keeps its name. Its `minimum`, the value at the root, is what `find_min` returns.

The variant is the representation: Why3 builds the children with `Node r2 x2 r1`, so the heap is the left-child/next-sibling
encoding of the nodes, and the two fields below carry it. In Odin that is the same shape as in `pairing_heap`; what differs
is where a tree is taken out of the chain of children, and copied on its own.
*/

Tree :: struct {
	value: int,
	child: ^Tree, // left: the children of this value
	next:  ^Tree, // right: the next sibling
}

/* @Verif
size :: pred(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.child) + size(t.next) }
count :: pred(t: ^Tree, x: int) -> Nat { 0 if t == nil else (1 if t.value == x else 0) + count(t.child, x) + count(t.next, x) }

// No root of the tree of children is less than x
le_root :: pred(x: int, h: ^Tree) -> bool { h == nil || x <= h.value }
le_root_tree :: pred(x: int, t: ^Tree) -> bool { t == nil || x <= t.value && le_root_tree(x, t.next) }
// Every tree of a forest, its children first
heap_tree :: pred(t: ^Tree) -> bool { t == nil || le_root_tree(t.value, t.child) && heap_tree(t.child) && heap_tree(t.next) }
// A heap is one node, no greater than its children, and those are a forest of heaps
heap :: pred(h: ^Tree) -> bool { h == nil || h.next == nil && le_root_tree(h.value, h.child) && heap_tree(h.child) }

le_root_trans :: lemma(h: ^Tree, x, y: int) { requires le_root(x, h) && y <= x ensures le_root(y, h) }
le_root_tree_trans :: lemma(t: ^Tree, x, y: int) { requires le_root_tree(x, t) && y <= x ensures le_root_tree(y, t) }
// A value that is below a whole forest is below everything in it
mem_heap_tree :: lemma(t: ^Tree, x, y: int) { requires heap_tree(t) && le_root_tree(x, t) && count(t, y) > 0 ensures x <= y }
mem_heap :: lemma(h: ^Tree, x, y: int) { requires heap(h) && le_root(x, h) && count(h, y) > 0 ensures x <= y }
// Why3's is_minimum, over `mem` and `count`, with the heap first as everywhere here
is_minimum :: pred(h: ^Tree, x: int) -> bool { count(h, x) > 0 && forall y: int :: count(h, y) > 0 ==> x <= y }
// What the axiom minimum_def says in Why3: the root of a heap is its least value
root_is_minimum :: lemma(h: ^Tree) {
	requires heap(h) && h != nil
	ensures is_minimum(h, h.value)
}
size_empty :: lemma(h: ^Tree) { ensures (size(h) == 0) == (h == nil) }
*/

// @Verif requires heap(a) && heap(b)
// @Verif ensures heap(result) && size(result) == size(a) + size(b)
// @Verif ensures forall x: int :: count(result, x) == count(a, x) + count(b, x)
merge :: proc(a, b: ^Tree) -> ^Tree {
	if a == nil do return b
	if b == nil do return a
	if a.value <= b.value do return new_clone(Tree{a.value, new_clone(Tree{b.value, b.child, a.child}), nil})
	return new_clone(Tree{b.value, new_clone(Tree{a.value, a.child, b.child}), nil})
}

// @Verif requires heap(h)
// @Verif ensures heap(result) && size(result) == size(h) + 1
// @Verif ensures count(result, x) == count(h, x) + 1 && forall y: int :: y != x ==> count(result, y) == count(h, y)
insert :: proc(x: int, h: ^Tree) -> ^Tree {
	return merge(new_clone(Tree{x, nil, nil}), h)
}

// @Verif requires heap(h) && h != nil
// @Verif ensures result == h.value && is_minimum(h, result)
find_min :: proc(h: ^Tree) -> int {
	return h.value
}

// The children are merged two at a time from the left, and then the results from the right; the sibling chain of the tree of
// children is exactly that list, and the first two are copied without the siblings behind them, which is Why3's `T x l`.
// @Verif requires heap_tree(t)
// @Verif ensures heap(result) && size(result) == size(t)
// @Verif ensures forall x: int :: count(result, x) == count(t, x)
// @Verif decreases size(t)
merge_pairs :: proc(t: ^Tree) -> ^Tree {
	if t == nil do return nil
	if t.next == nil do return t
	first := merge(new_clone(Tree{t.value, t.child, nil}), new_clone(Tree{t.next.value, t.next.child, nil}))
	return merge(first, merge_pairs(t.next.next))
}

// @Verif requires heap(h) && h != nil
// @Verif ensures heap(result) && size(result) == size(h) - 1
// @Verif ensures count(result, h.value) == count(h, h.value) - 1
// @Verif ensures forall y: int :: y != h.value ==> count(result, y) == count(h, y)
delete_min :: proc(h: ^Tree) -> ^Tree {
	return merge_pairs(h.child)
}

// THE REST OF THE INTERFACE: `empty`, `is_empty` and `size`. Why3's `empty` is a constant; here it is a call with nothing to
// do.

// @Verif ensures heap(result) && size(result) == 0 && forall x: int :: count(result, x) == 0
empty :: proc() -> ^Tree {
	return nil
}

// @Verif ensures result == (size(h) == 0)
is_empty :: proc(h: ^Tree) -> bool {
	return h == nil
}

// @Verif requires size(h) <= max(int)
// @Verif ensures result == size(h)
// @Verif decreases size(h)
heap_size :: proc(h: ^Tree) -> int {
	if h == nil do return 0
	return 1 + heap_size(h.child) + heap_size(h.next)
}
