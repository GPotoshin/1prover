package pairing_heap

/*
Pairing heaps, translated from the Why3 gallery, entry "pairing_heap":
https://toccata.gitlabpages.inria.fr/toccata/gallery/pairing_heap.en.html

A heap is one tree, or nothing. A tree is a value with a list of children, and the left-child/next-sibling encoding makes
both chains the same pointer: `value` with `child` for the first child and `next` for the next sibling. Every tree is a
pairing heap of its own: its root is no greater than the roots of its children, and that goes for every node.

Nothing is ever changed, so an old heap stays what it was, and heaps can share their parts. Why3's content of a heap is the
function `occ_heap` and `size_heap`; here they are `count` and `size`, its `heap_list` and `heap_tree` are `is_forest` and
`is_heap`, and the order of the values is in `is_below`, which is its `le_roots`. Why3's `raw_heap = E | H tree` is a pointer
with nil for `E`, and its `H t` -- one tree, with no sibling -- is the `h.next == nil` in `is_heap`. Its `minimum` is the
value at the root, which is what `find_min` returns.
*/

Tree :: struct {
	value: int,
	child: ^Tree, // the first child, and the rest of the children after it through `next`
	next:  ^Tree, // the next sibling
}

/* @Verif
size :: func(h: ^Tree) -> Nat { 0 if h == nil else 1 + size(h.child) + size(h.next) }
count :: func(h: ^Tree, x: int) -> Nat { 0 if h == nil else (1 if h.value == x else 0) + count(h.child, x) + count(h.next, x) }

// No root in the sibling chain is less than x
is_below :: pred(x: int, h: ^Tree) -> bool { h == nil || x <= h.value && is_below(x, h.next) }
// Every tree of a list of trees is a heap of its own
is_forest :: pred(h: ^Tree) -> bool { h == nil || is_below(h.value, h.child) && is_forest(h.child) && is_forest(h.next) }
// A heap is one tree: its root is no greater than its children, and those are a forest
is_heap :: pred(h: ^Tree) -> bool { h == nil || h.next == nil && is_below(h.value, h.child) && is_forest(h.child) }

is_below_less :: lemma(h: ^Tree, x, y: int) { requires is_below(x, h) && y <= x ensures is_below(y, h) }
// A value that is below a whole forest is below everything in it. That is what makes a root the least value.
below_all :: lemma(h: ^Tree, x, y: int) { requires is_forest(h) && is_below(x, h) && count(h, y) > 0 ensures x <= y }
size_empty :: lemma(h: ^Tree) { ensures (size(h) == 0) == (h == nil) }

// What Why3 says with its function `minimum`, which is the value at the root of the one tree
is_minimum :: pred(h: ^Tree, x: int) -> bool { count(h, x) > 0 && forall y: int :: count(h, y) > 0 ==> x <= y }
root_is_minimum :: lemma(h: ^Tree) { requires is_heap(h) && h != nil ensures is_minimum(h, h.value) }
*/

// @Verif requires is_heap(a) && is_heap(b)
// @Verif ensures is_heap(result) && size(result) == size(a) + size(b)
// @Verif ensures forall x: int :: count(result, x) == count(a, x) + count(b, x)
merge :: proc(a, b: ^Tree) -> ^Tree {
	if a == nil do return b
	if b == nil do return a
	if a.value <= b.value do return new_clone(Tree{a.value, new_clone(Tree{b.value, b.child, a.child}), nil})
	return new_clone(Tree{b.value, new_clone(Tree{a.value, a.child, b.child}), nil})
}

// @Verif requires is_heap(h)
// @Verif ensures is_heap(result) && size(result) == size(h) + 1
// @Verif ensures count(result, x) == count(h, x) + 1 && forall y: int :: y != x ==> count(result, y) == count(h, y)
insert :: proc(x: int, h: ^Tree) -> ^Tree {
	return merge(new_clone(Tree{x, nil, nil}), h)
}

// The least value is the root of the one tree, and no value is less than it.
// @Verif requires is_heap(h) && h != nil
// @Verif ensures result == h.value && is_minimum(h, result)
find_min :: proc(h: ^Tree) -> int {
	return h.value
}

// Merging the children two at a time, from the left, and then the results from the right. The two that are merged first are
// the trees `H t` that Why3 takes out of the list, so each is copied without the siblings behind it.
// @Verif requires is_forest(l)
// @Verif ensures is_heap(result) && size(result) == size(l)
// @Verif ensures forall x: int :: count(result, x) == count(l, x)
// @Verif decreases size(l)
merge_pairs :: proc(l: ^Tree) -> ^Tree {
	if l == nil do return nil
	if l.next == nil do return l
	first := merge(new_clone(Tree{l.value, l.child, nil}), new_clone(Tree{l.next.value, l.next.child, nil}))
	return merge(first, merge_pairs(l.next.next))
}

// @Verif requires is_heap(h) && h != nil
// @Verif ensures is_heap(result) && size(result) == size(h) - 1
// @Verif ensures count(result, h.value) == count(h, h.value) - 1
// @Verif ensures forall y: int :: y != h.value ==> count(result, y) == count(h, y)
delete_min :: proc(h: ^Tree) -> ^Tree {
	return merge_pairs(h.child)
}

// THE REST OF THE INTERFACE: `empty`, `is_empty` and `size` of the module Heap that the module Correct clones. Why3's `empty`
// is a constant; here it is a call with nothing to do.

// @Verif ensures size(result) == 0 && forall x: int :: count(result, x) == 0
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
