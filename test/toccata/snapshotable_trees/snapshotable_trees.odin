package snapshotable_trees

// Snapshotable trees (Why3 gallery, examples/snapshotable_trees.mlw). A purely applicative binary search tree, an iterator
// over it that is a stack of (element, right subtree) pairs, and a mutable cell that holds the current tree: a snapshot is
// just the old tree, which nothing ever changes.

Tree :: struct {
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

// Next x r e: the element x, then the elements of r, then those of e. Done is nil.
Enum :: struct {
	value: int,
	right: ^Tree,
	next:  ^Enum,
}

Iterator :: struct {
	it: ^Enum,
}

Itree :: struct {
	tree: ^Tree,
}

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }
mem :: pred(x: int, t: ^Tree) -> bool { t != nil && (mem(x, t.left) || x == t.value || mem(x, t.right)) }
// Compare against every member so insertion's membership contract can be used directly.
lt_tree :: pred(x: int, t: ^Tree) -> bool { forall y: int :: mem(y, t) ==> y < x }
gt_tree :: pred(x: int, t: ^Tree) -> bool { forall y: int :: mem(y, t) ==> x < y }
bst :: pred(t: ^Tree) -> bool { t == nil || (bst(t.left) && bst(t.right) && lt_tree(t.value, t.left) && gt_tree(t.value, t.right)) }

enum_length :: func(e: ^Enum) -> Nat { 0 if e == nil else 1 + size(e.right) + enum_length(e.next) }
nth_in_order :: func(t: ^Tree, i: int) -> int {
	0 if t == nil else
	(nth_in_order(t.left, i) if i < size(t.left) else
	 (t.value if i == size(t.left) else nth_in_order(t.right, i - size(t.left) - 1)))
}
nth_enum :: func(e: ^Enum, i: int) -> int {
	0 if e == nil else
	(e.value if i <= 0 else
	 (nth_in_order(e.right, i - 1) if i <= size(e.right) else nth_enum(e.next, i - 1 - size(e.right))))
}
*/

/* @Verif
requires bst(t)
decreases size(t)
ensures result == mem(x, t)
*/
bst_mem :: proc(x: int, t: ^Tree) -> bool {
	if t == nil do return false
	if x < t.value do return bst_mem(x, t.left)
	return x == t.value || bst_mem(x, t.right)
}

// The tree with x in it, x once only.
/* @Verif
requires bst(t)
decreases size(t)
ensures bst(result)
ensures forall y: int :: mem(y, result) == (y == x || mem(y, t))
*/
bst_add :: proc(x: int, t: ^Tree) -> ^Tree {
	if t == nil do return new_clone(Tree{nil, x, nil})
	if x == t.value do return t
	if x < t.value do return new_clone(Tree{bst_add(x, t.left), t.value, t.right})
	return new_clone(Tree{t.left, t.value, bst_add(x, t.right)})
}

// The enum of t, prepended to the enum e: the left spine of t, with every ancestor on it.
/* @Verif
decreases size(t)
ensures enum_length(result) == enum_length(e) + size(t)
*/
spine :: proc(t: ^Tree, e: ^Enum) -> ^Enum {
	if t == nil do return e
	return spine(t.left, new_clone(Enum{t.value, t.right, e}))
}

/* @Verif
requires i != nil
ensures enum_length(i.it) == size(t)
*/
create_iterator :: proc(i: ^Iterator, t: ^Tree) {
	i.it = spine(t, nil)
}

/* @Verif
requires i != nil
ensures result == (i.it != nil)
*/
has_next :: proc(i: ^Iterator) -> bool {
	return i.it != nil
}

// The next element, and the iterator moved past it.
/* @Verif
requires i != nil && i.it != nil
ensures result == old(i.it).value
*/
next :: proc(i: ^Iterator) -> int {
	x := i.it.value
	i.it = spine(i.it.right, i.it.next)
	return x
}

/* @Verif
requires t != nil && bst(t.tree)
ensures bst(t.tree)
ensures forall y: int :: mem(y, t.tree) == (y == x || mem(y, old(t.tree)))
*/
add :: proc(t: ^Itree, x: int) -> bool {
	if bst_mem(x, t.tree) do return false
	t.tree = bst_add(x, t.tree)
	return true
}

/* @Verif
requires t != nil && bst(t.tree)
ensures result == mem(x, t.tree)
*/
contains :: proc(t: ^Itree, x: int) -> bool {
	return bst_mem(x, t.tree)
}

// A snapshot is the tree itself, which no operation ever changes.
/* @Verif
requires t != nil
ensures result.tree == t.tree
*/
snapshot :: proc(t: ^Itree) -> ^Itree {
	return new_clone(Itree{t.tree})
}
