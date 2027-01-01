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
height :: func(t: ^Tree) -> Nat {
	0 if t == nil else 1 + max(height(t.left), height(t.right))
}

size :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }

// the stored height is the computed one
wf :: pred(t: ^Tree) -> bool {
	t == nil || (t.h == height(t) && wf(t.left) && wf(t.right))
}

mem :: pred(y: Zahl, t: ^Tree) -> bool { t != nil && (mem(y, t.left) || y == t.value || mem(y, t.right)) }

// everything in t is below y
tree_lt :: pred(t: ^Tree, y: Zahl) -> bool { t == nil || (t.value < y && tree_lt(t.left, y) && tree_lt(t.right, y)) }

// everything in t is above y
lt_tree :: pred(y: Zahl, t: ^Tree) -> bool { t == nil || (y < t.value && lt_tree(y, t.left) && lt_tree(y, t.right)) }

lower_bound :: lemma(t: ^Tree, x, y: Zahl) {
	requires lt_tree(x, t) && y <= x
	decreases t
	ensures lt_tree(y, t)
}
upper_bound :: lemma(t: ^Tree, x, y: Zahl) {
	requires tree_lt(t, x) && x <= y
	decreases t
	ensures tree_lt(t, y)
}
all_greater :: lemma(t: ^Tree, x: Zahl) {
	requires forall k: Zahl :: mem(k, t) ==> x < k
	decreases t
	assert t != nil ==> mem(t.value, t)
	assert t != nil ==> forall k: Zahl :: mem(k, t.left) ==> mem(k, t)
	assert t != nil ==> forall k: Zahl :: mem(k, t.right) ==> mem(k, t)
	ensures lt_tree(x, t)
}
below_keys :: lemma(t: ^Tree, x, y: Zahl) {
	requires tree_lt(t, y) && mem(x, t)
	decreases t
	ensures x < y
}
above_keys :: lemma(t: ^Tree, x, y: Zahl) {
	requires lt_tree(y, t) && mem(x, t)
	decreases t
	ensures y < x
}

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
ensures result != nil && wf(result)
ensures bst(l) && bst(r) && tree_lt(l, x) && lt_tree(x, r) ==> bst(result)
ensures avl(l) && avl(r) && height(l) <= height(r) + 1 && height(r) <= height(l) + 1 ==> avl(result)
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
ensures wf(result)
ensures bst(result)
ensures left_rotation(t, result)
ensures forall z: Zahl :: tree_lt(t, z) ==> tree_lt(result, z)
ensures forall z: Zahl :: lt_tree(z, t) ==> lt_tree(z, result)
ensures forall y: Zahl :: mem(y, result) == mem(y, t)
*/
rotate_left :: proc(t: ^Tree) -> (result: ^Tree) {
	a, x := t.left, t.value
	b, y, c := t.right.left, t.right.value, t.right.right
	// @Verif use upper_bound(a, x, y)
	return node(node(a, x, b), y, c)
}

/* @Verif
requires wf(t) && bst(t) && t != nil && t.left != nil
ensures wf(result)
ensures bst(result)
ensures right_rotation(t, result)
ensures forall z: Zahl :: tree_lt(t, z) ==> tree_lt(result, z)
ensures forall z: Zahl :: lt_tree(z, t) ==> lt_tree(z, result)
ensures forall y: Zahl :: mem(y, result) == mem(y, t)
*/
rotate_right :: proc(t: ^Tree) -> (result: ^Tree) {
	a, x, b := t.left.left, t.left.value, t.left.right
	y, c := t.value, t.right
	// @Verif use lower_bound(c, y, x)
	return node(a, x, node(b, y, c))
}

// the right spine is the tall one
/* @Verif
requires wf(l) && wf(r) && bst(l) && tree_lt(l, x) && bst(r) && lt_tree(x, r)
requires avl(l) && avl(r) && height(l) >= height(r) + 2
decreases height(l)
ensures wf(result)
ensures bst(result)
ensures avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
ensures forall z: Zahl :: x < z && tree_lt(l, z) && tree_lt(r, z) ==> tree_lt(result, z)
ensures forall z: Zahl :: z < x && lt_tree(z, l) && lt_tree(z, r) ==> lt_tree(z, result)
ensures height_kept_right(l, result)
*/
join_right :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	ll, lx, lr := l.left, l.value, l.right
	// @Verif use lower_bound(r, x, lx)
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
ensures wf(result)
ensures bst(result)
ensures avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
ensures forall z: Zahl :: x < z && tree_lt(l, z) && tree_lt(r, z) ==> tree_lt(result, z)
ensures forall z: Zahl :: z < x && lt_tree(z, l) && lt_tree(z, r) ==> lt_tree(z, result)
ensures height_kept_left(r, result)
*/
join_left :: proc(l: ^Tree, x: int, r: ^Tree) -> (result: ^Tree) {
	rl, rx, rr := r.left, r.value, r.right
	// @Verif use upper_bound(l, x, rx)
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
ensures wf(result)
ensures bst(result)
ensures avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, l) || y == x || mem(y, r))
ensures forall z: Zahl :: x < z && tree_lt(l, z) && tree_lt(r, z) ==> tree_lt(result, z)
ensures forall z: Zahl :: z < x && lt_tree(z, l) && lt_tree(z, r) ==> lt_tree(z, result)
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
ensures forall z: Zahl :: tree_lt(t, z) ==> tree_lt(l, z) && tree_lt(r, z)
ensures forall z: Zahl :: lt_tree(z, t) ==> lt_tree(z, l) && lt_tree(z, r)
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
ensures wf(result)
ensures bst(result)
ensures avl(result)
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
ensures mem(m, t)
ensures forall z: Zahl :: lt_tree(z, t) ==> z < m && lt_tree(z, r)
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
ensures wf(result)
ensures bst(result)
ensures avl(result)
ensures forall x: Zahl :: mem(x, result) == (mem(x, l) || mem(x, r))
*/
join2 :: proc(l, r: ^Tree) -> (result: ^Tree) {
	if l == nil do return r
	l2, k := split_last(l)
	// @Verif use all_greater(r, k)
	return join(l2, k, r)
}

// The gallery listing stops before the body of `delete`. The statement is what is ported: remove the
// value, keep a tree that still has exactly the other values in it.
/* @Verif
requires wf(t) && bst(t) && avl(t)
ensures wf(result)
ensures bst(result)
ensures avl(result)
ensures forall y: Zahl :: mem(y, result) == (mem(y, t) && y != x)
*/
delete :: proc(x: int, t: ^Tree) -> (result: ^Tree) {
	l, _, r := split(t, x)
	// @Verif assert forall k: Zahl :: mem(k, l) ==> k < x
	// @Verif assert forall k: Zahl :: mem(k, r) ==> x < k
	return join2(l, r)
}
