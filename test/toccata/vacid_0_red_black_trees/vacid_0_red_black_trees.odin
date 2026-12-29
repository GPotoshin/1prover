package vacid_0_red_black_trees

/*
Red-black trees and the VACID-0 map they hold, from the Why3 gallery entry "vacid_0_red_black_trees"
(examples/vacid_0_red_black_trees.mlw):
https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_red_black_trees.en.html

A red-black tree is a binary search tree in which no red node has a red son and every path from the root to a leaf has
the same number of black nodes; that number is `rbtree n t`'s n. Inserting can make a red node red at the top, which is
`almost_rbtree`: the tree is right, and only the root may break the rule, so one recolouring of the root fixes it.

Two modules. RedBlackTree is the tree: find, and insert with a left or a right rotation cooked into lbalance and
rbalance, and add that makes the root black. Vacid0 is the map of the VACID-0 benchmarks built on it: a default value and
a tree, where reading a key that was never written gives the default, and `remove` writes the default over the key. The
source has no deletion of a node, and the port does not add one.

Why3's trees are values that share their subtrees; a node is made with new_clone here, which is the same thing with
mutable pointers. Nothing is ever written into a node that is already there.

The proof tracks key bounds through rotations and uses the left spine to witness black height.
*/

Color :: enum {
	Red,
	Black,
}

Node :: struct {
	color: Color,
	left:  ^Node,
	key:   int,
	value: int,
	right: ^Node,
}

// The VACID-0 map: what a key that was never written reads as, and the tree of the keys that were.
Rbt :: struct {
	default: int,
	tree:    ^Node,
}

/* @Verif
// The pair (k, v) is in the tree
memt :: pred(t: ^Node, k: Zahl, v: Zahl) -> bool {
	t != nil && ((t.key == k && t.value == v) || memt(t.left, k, v) || memt(t.right, k, v))
}

// Everything in the tree is less than x, or greater than x
lt_tree :: pred(x: Zahl, t: ^Node) -> bool { t == nil || (t.key < x && lt_tree(x, t.left) && lt_tree(x, t.right)) }
gt_tree :: pred(x: Zahl, t: ^Node) -> bool { t == nil || (x < t.key && gt_tree(x, t.left) && gt_tree(x, t.right)) }

// A binary search tree: the keys on the left are smaller and the keys on the right are greater
bst :: pred(t: ^Node) -> bool {
	t == nil || (bst(t.left) && bst(t.right) && lt_tree(t.key, t.left) && gt_tree(t.key, t.right))
}

// No red node has a red son
is_not_red :: pred(t: ^Node) -> bool { t == nil || t.color == .Black }

// Every path from the root to a leaf has exactly n black nodes, and no red node has a red son
rbtree :: pred(n: Zahl, t: ^Node) -> bool {
	(n == 0) if t == nil else
		((rbtree(n, t.left) && rbtree(n, t.right) && is_not_red(t.left) && is_not_red(t.right)) if t.color == .Red
		 else (rbtree(n - 1, t.left) && rbtree(n - 1, t.right)))
}

// The same, with a red root allowed: what an insertion gives before the root is made black again
almost_rbtree :: pred(n: Zahl, t: ^Node) -> bool {
	(n == 0) if t == nil else
		((rbtree(n, t.left) && rbtree(n, t.right)) if t.color == .Red
		 else (rbtree(n - 1, t.left) && rbtree(n - 1, t.right)))
}

// Choose a concrete witness for the existential black height, following the left spine.
depth :: pred(t: ^Node) -> Zahl {
	0 if t == nil else depth(t.left) + (1 if t.color == .Black else 0)
}
height_unique :: lemma(t: ^Node, n: Zahl) {
	requires rbtree(n, t)
	decreases t
	ensures n == depth(t)
}
blacken :: lemma(t, u: ^Node, n: Zahl) {
	requires t != nil && u != nil && u.color == .Black && u.left == t.left && u.right == t.right
	requires almost_rbtree(n, t)
	ensures rbtree(n + (1 if t.color == .Red else 0), u)
}

// What the VACID-0 map promises: a red-black search tree, and a key reads as the default only if it is not in it
inv :: pred(r: Rbt) -> bool { bst(r.tree) && exists n: Zahl :: rbtree(n, r.tree) }

mem :: pred(r: Rbt, k: Zahl, v: Zahl) -> bool {
	memt(r.tree, k, v) || (v == r.default && forall v2: Zahl :: !memt(r.tree, k, v2))
}

// THE LEMMAS OF THE SOURCE, as many of them as say something about a tree that is already there
lt_key :: lemma(x, k, v: Zahl, t: ^Node) {
	requires lt_tree(x, t) && memt(t, k, v)
	decreases t
	ensures k < x
}
gt_key :: lemma(x, k, v: Zahl, t: ^Node) {
	requires gt_tree(x, t) && memt(t, k, v)
	decreases t
	ensures x < k
}
lift_lt :: lemma(t: ^Node, x, y: Zahl) {
	requires lt_tree(x, t) && x <= y
	decreases t
	ensures lt_tree(y, t)
}
lift_gt :: lemma(t: ^Node, x, y: Zahl) {
	requires gt_tree(x, t) && y <= x
	decreases t
	ensures gt_tree(y, t)
}
lt_tree_node :: lemma(x: Zahl, t: ^Node) {
	requires t != nil && lt_tree(x, t.left) && lt_tree(x, t.right) && t.key < x
	ensures lt_tree(x, t)
}
gt_tree_node :: lemma(x: Zahl, t: ^Node) {
	requires t != nil && gt_tree(x, t.left) && gt_tree(x, t.right) && x < t.key
	ensures gt_tree(x, t)
}
lt_left :: lemma(x: Zahl, t: ^Node) { requires t != nil && lt_tree(x, t)  ensures lt_tree(x, t.left) }
lt_right :: lemma(x: Zahl, t: ^Node) { requires t != nil && lt_tree(x, t)  ensures lt_tree(x, t.right) }
gt_left :: lemma(x: Zahl, t: ^Node) { requires t != nil && gt_tree(x, t)  ensures gt_tree(x, t.left) }
gt_right :: lemma(x: Zahl, t: ^Node) { requires t != nil && gt_tree(x, t)  ensures gt_tree(x, t.right) }
bst_left :: lemma(t: ^Node) { requires t != nil && bst(t)  ensures bst(t.left) }
bst_right :: lemma(t: ^Node) { requires t != nil && bst(t)  ensures bst(t.right) }
rbtree_almost_rbtree :: lemma(n: Zahl, t: ^Node) { requires rbtree(n, t)  ensures almost_rbtree(n, t) }
almost_rbtree_rbtree_black :: lemma(n: Zahl, t: ^Node) {
	requires almost_rbtree(n, t) && t != nil && t.color == .Black
	ensures rbtree(n, t)
}
*/

// @Verif ensures result != nil && result.color == color && result.left == left && result.key == key && result.value == value && result.right == right
node :: proc(color: Color, left: ^Node, key: int, value: int, right: ^Node) -> ^Node {
	return new_clone(Node{color = color, left = left, key = key, value = value, right = right})
}

// A NODE WITH ITS SEARCH ORDER REWRITTEN (only black nodes get here)

/* @Verif
requires lt_tree(key, l) && gt_tree(key, r) && bst(l) && bst(r)
ensures bst(result)
ensures forall z: Zahl :: key < z && lt_tree(z, l) && lt_tree(z, r) ==> lt_tree(z, result)
ensures forall z: Zahl :: z < key && gt_tree(z, l) && gt_tree(z, r) ==> gt_tree(z, result)
ensures forall n: Zahl :: almost_rbtree(n, l) && rbtree(n, r) ==> rbtree(n + 1, result)
ensures forall k2, v2: Zahl :: memt(result, k2, v2) == (v2 == value if k2 == key else (memt(l, k2, v2) || memt(r, k2, v2)))
*/
lbalance :: proc(l: ^Node, key: int, value: int, r: ^Node) -> ^Node {
	if l != nil && l.color == .Red {
		if l.left != nil && l.left.color == .Red {
			inner := l.left
			// @Verif use lift_gt(r, key, l.key)
			return node(.Red, node(.Black, inner.left, inner.key, inner.value, inner.right), l.key, l.value, node(.Black, l.right, key, value, r))
		}
		if l.right != nil && l.right.color == .Red {
			inner := l.right
			// @Verif use lift_gt(r, key, inner.key)
			// @Verif use lift_lt(l.left, l.key, inner.key)
			return node(.Red, node(.Black, l.left, l.key, l.value, inner.left), inner.key, inner.value, node(.Black, inner.right, key, value, r))
		}
	}
	return node(.Black, l, key, value, r)
}

/* @Verif
requires lt_tree(key, l) && gt_tree(key, r) && bst(l) && bst(r)
ensures bst(result)
ensures forall z: Zahl :: key < z && lt_tree(z, l) && lt_tree(z, r) ==> lt_tree(z, result)
ensures forall z: Zahl :: z < key && gt_tree(z, l) && gt_tree(z, r) ==> gt_tree(z, result)
ensures forall n: Zahl :: almost_rbtree(n, r) && rbtree(n, l) ==> rbtree(n + 1, result)
ensures forall k2, v2: Zahl :: memt(result, k2, v2) == (v2 == value if k2 == key else (memt(l, k2, v2) || memt(r, k2, v2)))
*/
rbalance :: proc(l: ^Node, key: int, value: int, r: ^Node) -> ^Node {
	if r != nil && r.color == .Red {
		if r.left != nil && r.left.color == .Red {
			inner := r.left
			// @Verif use lift_lt(l, key, inner.key)
			// @Verif use lift_gt(r.right, r.key, inner.key)
			return node(.Red, node(.Black, l, key, value, inner.left), inner.key, inner.value, node(.Black, inner.right, r.key, r.value, r.right))
		}
		if r.right != nil && r.right.color == .Red {
			inner := r.right
			// @Verif use lift_lt(l, key, r.key)
			return node(.Red, node(.Black, l, key, value, r.left), r.key, r.value, node(.Black, inner.left, inner.key, inner.value, inner.right))
		}
	}
	return node(.Black, l, key, value, r)
}

// THE TREE

/* @Verif
requires bst(t)
ensures found ==> memt(t, k, value)
ensures !found ==> forall v2: Zahl :: !memt(t, k, v2)
*/
find :: proc(t: ^Node, k: int) -> (value: int, found: bool) {
	if t == nil do return 0, false
	if k == t.key do return t.value, true
	if k < t.key do return find(t.left, k)
	return find(t.right, k)
}

// `insert` puts the pair in, with a red-red pair at the top if the tree was black at the root; `add` makes the root black
/* @Verif
requires bst(t) && exists n: Zahl :: rbtree(n, t)
ensures result != nil && bst(result)
ensures forall z: Zahl :: k < z && lt_tree(z, t) ==> lt_tree(z, result)
ensures forall z: Zahl :: z < k && gt_tree(z, t) ==> gt_tree(z, result)
ensures forall n: Zahl :: rbtree(n, t) ==> almost_rbtree(n, result) && (is_not_red(t) ==> rbtree(n, result))
ensures memt(result, k, v)
ensures forall k2, v2: Zahl :: memt(result, k2, v2) == (v2 == v if k2 == k else memt(t, k2, v2))
*/
insert :: proc(t: ^Node, k: int, v: int) -> ^Node {
	if t == nil do return node(.Red, nil, k, v, nil)
	if t.color == .Red {
		if k < t.key do return node(.Red, insert(t.left, k, v), t.key, t.value, t.right)
		if t.key < k do return node(.Red, t.left, t.key, t.value, insert(t.right, k, v))
		return node(.Red, t.left, t.key, v, t.right)
	}
	if k < t.key do return lbalance(insert(t.left, k, v), t.key, t.value, t.right)
	if t.key < k do return rbalance(t.left, t.key, t.value, insert(t.right, k, v))
	return node(.Black, t.left, t.key, v, t.right)
}

/* @Verif
requires bst(t) && exists n: Zahl :: rbtree(n, t)
ensures bst(result) && (exists n: Zahl :: rbtree(n, result))
ensures memt(result, k, v)
ensures forall k2, v2: Zahl :: memt(result, k2, v2) == (v2 == v if k2 == k else memt(t, k2, v2))
*/
add :: proc(t: ^Node, k: int, v: int) -> ^Node {
	inserted := insert(t, k, v)
	if inserted == nil do return nil
	// @Verif assert rbtree(depth(t), t)
	root := node(.Black, inserted.left, inserted.key, inserted.value, inserted.right)
	// @Verif use blacken(inserted, root, depth(t))
	return root
}

// THE VACID-0 MAP

// @Verif ensures inv(result) && result.default == d && forall k, v: Zahl :: mem(result, k, v) == (v == d)
create :: proc(d: int) -> Rbt {
	return Rbt{default = d, tree = nil}
}

/* @Verif
requires m != nil && inv(m^)
ensures inv(m^)
ensures m.default == old(m.default)
ensures forall k2, v2: Zahl :: mem(m^, k2, v2) == (v2 == v if k2 == k else mem(old(m^), k2, v2))
*/
replace :: proc(m: ^Rbt, k: int, v: int) {
	m.tree = add(m.tree, k, v)
}

// @Verif requires m != nil && inv(m^)
// @Verif ensures mem(m^, k, result)
lookup :: proc(m: ^Rbt, k: int) -> int {
	value, found := find(m.tree, k)
	return value if found else m.default
}

// The easy way, as the source says: removing is writing the default over the key
/* @Verif
requires m != nil && inv(m^)
ensures inv(m^)
ensures m.default == old(m.default)
ensures forall k2, v2: Zahl :: mem(m^, k2, v2) == (v2 == m.default if k2 == k else mem(old(m^), k2, v2))
*/
remove :: proc(m: ^Rbt, k: int) {
	replace(m, k, m.default)
}
