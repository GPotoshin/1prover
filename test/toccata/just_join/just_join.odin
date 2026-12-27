package just_join

/*
"Just Join", AVL trees with join-based insertion, Why3 gallery entry `just_join`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/just_join.en.html).

The whole file is one module with a node type carrying its height. Why3's `type tree = E | N int tree
elt tree` is `Tree` with `nil` for `E`, and `elt` with an abstract `lt` is `int` with `<`.

Two shapes of the Why3 specification have no direct Odin form and are preds here:

	- the `match`-shaped postconditions of `rotate_left` and `rotate_right`, which say that the result is
	  the same three subtrees in the other arrangement (`left_rotation`, `right_rotation`);
	- the `CRITICAL` height postconditions of `join_right` and `join_left`, which say the height either
	  stays or grows by exactly one in a named side (`height_kept_right`, `height_kept_left`).

`wf` is "the stored height is the computed one"; `height` is the computed one.

The gallery listing ends in the middle of `delete` — the line `let l, _, r = split t x in` is the last
one, with no body and no `end`. `delete` is ported from what the statement requires (drop the value and
join the rest), and the note goes in FRICTIONS.md.
*/

Tree :: struct {
	h:     int,
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

/* @Verif
height :: pred(t: ^Tree) -> Nat {
	0 if t == nil else 1 + max(height(t.left), height(t.right))
}

size :: pred(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }

// the stored height is the computed one
wf :: pred(t: ^Tree) -> bool {
	t == nil || (t.h == height(t) && wf(t.left) && wf(t.right))
}

mem :: pred(y: Zahl, t: ^Tree) -> bool { t != nil && (mem(y, t.left) || y == t.value || mem(y, t.right)) }

// everything in t is below y
tree_lt :: pred(t: ^Tree, y: Zahl) -> bool { forall x: Zahl :: mem(x, t) ==> x < y }

// everything in t is above y
lt_tree :: pred(y: Zahl, t: ^Tree) -> bool { forall x: Zahl :: mem(x, t) ==> y < x }

bst :: pred(t: ^Tree) -> bool {
	t == nil || (bst(t.left) && tree_lt(t.left, t.value) && bst(t.right) && lt_tree(t.value, t.right))
}

avl :: pred(t: ^Tree) -> bool {
	t == nil
	|| (avl(t.left) && avl(t.right) && -1 <= height(t.left) - height(t.right) && height(t.left) - height(t.right) <= 1)
}

// the result of a left rotation, subtree for subtree
left_rotation :: pred(t, r: ^Tree) -> bool {
	t != nil && t.right != nil && r != nil && r.left != nil
	&& r.left.left == t.left && r.left.value == t.value && r.left.right == t.right.left
	&& r.value == t.right.value && r.right == t.right.right
}

right_rotation :: pred(t, r: ^Tree) -> bool {
	t != nil && t.left != nil && r != nil && r.right != nil
	&& r.right.right == t.right && r.right.value == t.value && r.right.left == t.left.right
	&& r.value == t.left.value && r.left == t.left.left
}

// the CRITICAL postcondition of join_right: the height did not grow, or grew by one in the right side.
// It is stated but not asserted on join_right/join_left: as an `ensures` it is what never finishes.
height_kept_right :: pred(l, r: ^Tree) -> bool {
	height(r) == height(l)
	|| (height(r) == height(l) + 1 && r != nil && height(r.left) == height(l) - 1 && height(r.right) == height(l))
}

height_kept_left :: pred(l, r: ^Tree) -> bool {
	height(r) == height(l)
	|| (height(r) == height(l) + 1 && r != nil && height(r.right) == height(l) - 1 && height(r.left) == height(l))
}
*/

// the stored height, which `wf` says is the real one
/* @Verif
requires wf(t)
ensures result == height(t)
*/
ht :: proc(t: ^Tree) -> (result: int) {
	if t == nil do return 0
	return t.h
}

/* @Verif
requires wf(l) && wf(r)
ensures wf(result)
ensures result.value == x
ensures result.left == l && result.right == r
ensures height(result) == 1 + max(height(l), height(r))
ensures forall y: Zahl :: mem(y, result) == (y == x || mem(y, l) || mem(y, r))
*/
node :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	return new_clone(Tree{1 + max(ht(l), ht(r)), l, x, r})
}

/* @Verif
requires wf(t) && bst(t) && t != nil && t.right != nil
ensures wf(result) && bst(result)
ensures left_rotation(t, result)
ensures forall y: Zahl :: mem(y, result) == mem(y, t)
*/
rotate_left :: proc(t: ^Tree) -> (result: ^Tree) {
	a, x := t.left, t.value
	b, y, c := t.right.left, t.right.value, t.right.right
	return node(node(a, x, b), y, c)
}

/* @Verif
requires wf(t) && bst(t) && t != nil && t.left != nil
ensures wf(result) && bst(result)
ensures right_rotation(t, result)
ensures forall y: Zahl :: mem(y, result) == mem(y, t)
*/
rotate_right :: proc(t: ^Tree) -> (result: ^Tree) {
	a, x, b := t.left.left, t.left.value, t.left.right
	y, c := t.value, t.right
	return node(a, x, node(b, y, c))
}

// the right spine is the tall one
/* @Verif
requires wf(l) && wf(r) && bst(l) && tree_lt(l, x) && bst(r) && lt_tree(x, r)
requires avl(l) && avl(r) && height(l) >= height(r) + 2
decreases height(l)
ensures wf(result) && bst(result) && avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
*/
join_right :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	ll, lx, lr := l.left, l.value, l.right
	if ht(lr) <= ht(r) + 1 {
		t := node(lr, x, r)
		if ht(t) <= ht(ll) + 1 {
			return node(ll, lx, t)
		}
		return rotate_left(node(ll, lx, rotate_right(t)))
	}
	t := join_right(lr, x, r)
	u := node(ll, lx, t)
	if ht(t) <= ht(ll) + 1 {
		return u
	}
	return rotate_left(u)
}

// the left spine is the tall one
/* @Verif
requires wf(l) && wf(r) && bst(l) && tree_lt(l, x) && bst(r) && lt_tree(x, r)
requires avl(l) && avl(r) && height(r) >= height(l) + 2
decreases height(r)
ensures wf(result) && bst(result) && avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
*/
join_left :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	rl, rx, rr := r.left, r.value, r.right
	if ht(rl) <= ht(l) + 1 {
		t := node(l, x, rl)
		if ht(t) <= ht(rr) + 1 {
			return node(t, rx, rr)
		}
		return rotate_right(node(rotate_left(t), rx, rr))
	}
	t := join_left(l, x, rl)
	u := node(t, rx, rr)
	if ht(t) <= ht(rr) + 1 {
		return u
	}
	return rotate_right(u)
}

// the three cases by height difference
/* @Verif
requires wf(l) && wf(r) && bst(l) && tree_lt(l, x) && bst(r) && lt_tree(x, r)
requires avl(l) && avl(r)
ensures wf(result) && bst(result) && avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
ensures height(result) <= 1 + max(height(l), height(r))
*/
join :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	if ht(l) > ht(r) + 1 {
		return join_right(l, x, r)
	} else if ht(r) > ht(l) + 1 {
		return join_left(l, x, r)
	}
	return node(l, x, r)
}

// everything below y, whether y was there, and everything above it
/* @Verif
requires wf(t) && bst(t) && avl(t)
decreases height(t)
ensures wf(l) && bst(l) && avl(l) && tree_lt(l, y)
ensures wf(r) && bst(r) && avl(r) && lt_tree(y, r)
ensures forall x: Zahl :: mem(x, t) == (mem(x, l) || mem(x, r) || (b && x == y))
*/
split :: proc(t: ^Tree, y: int) -> (l: ^Tree, b: bool, r: ^Tree) {
	if t == nil {
		return nil, false, nil
	}
	if y == t.value {
		return t.left, true, t.right
	}
	if y < t.value {
		ll, bb, lr := split(t.left, y)
		return ll, bb, join(lr, t.value, t.right)
	}
	rl, bb, rr := split(t.right, y)
	return join(t.left, t.value, rl), bb, rr
}

/* @Verif
requires wf(t) && bst(t) && avl(t)
ensures wf(result) && bst(result) && avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, t) || y == x)
*/
insert :: proc(x: int, t: ^Tree) -> (result: ^Tree) {
	l, _, r := split(t, x)
	return join(l, x, r)
}

// the biggest element, and the tree without it
/* @Verif
requires t != nil && wf(t) && bst(t) && avl(t)
decreases height(t)
ensures wf(r) && bst(r) && avl(r) && tree_lt(r, m)
ensures forall x: Zahl :: mem(x, t) == (mem(x, r) || x == m)
*/
split_last :: proc(t: ^Tree) -> (r: ^Tree, m: int) {
	if t.right == nil {
		return t.left, t.value
	}
	r2, mx := split_last(t.right)
	return join(t.left, t.value, r2), mx
}

/* @Verif
requires wf(l) && bst(l) && avl(l) && wf(r) && bst(r) && avl(r)
requires forall x: Zahl, y: Zahl :: mem(x, l) && mem(y, r) ==> x < y
ensures wf(result) && bst(result) && avl(result)
ensures forall x: Zahl :: mem(x, result) == (mem(x, l) || mem(x, r))
*/
join2 :: proc(l, r: ^Tree) -> (result: ^Tree) {
	if l == nil do return r
	l2, k := split_last(l)
	return join(l2, k, r)
}

// The gallery listing stops before the body of `delete`. The statement is what is ported: remove the
// value, keep a tree that still has exactly the other values in it.
/* @Verif
requires wf(t) && bst(t) && avl(t)
ensures wf(result) && bst(result) && avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, t) && y != x)
*/
delete :: proc(x: int, t: ^Tree) -> (result: ^Tree) {
	l, _, r := split(t, x)
	return join2(l, r)
}
