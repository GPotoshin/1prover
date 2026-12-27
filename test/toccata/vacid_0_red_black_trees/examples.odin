package vacid_0_red_black_trees

import "core:fmt"

// odin run test/toccata/vacid_0_red_black_trees

// Every key in the tree is less than x, and the tree is in order
less_than :: proc(t: ^Node, x: int) -> bool {
	if t == nil do return true
	return t.key < x && less_than(t.left, x) && less_than(t.right, x)
}
greater_than :: proc(t: ^Node, x: int) -> bool {
	if t == nil do return true
	return x < t.key && greater_than(t.left, x) && greater_than(t.right, x)
}
in_order :: proc(t: ^Node) -> bool {
	if t == nil do return true
	return in_order(t.left) && in_order(t.right) && less_than(t.left, t.key) && greater_than(t.right, t.key)
}

// What `rbtree n t` says: no red node has a red son, and every path to a leaf has the same number of black nodes, which
// is what this returns (or -1 when the colours are wrong).
black_height :: proc(t: ^Node) -> int {
	if t == nil do return 0
	if t.color == .Red {
		if t.left != nil && t.left.color == .Red do return -1
		if t.right != nil && t.right.color == .Red do return -1
	}
	left, right := black_height(t.left), black_height(t.right)
	if left < 0 || left != right do return -1
	return left + (0 if t.color == .Red else 1)
}

node_count :: proc(t: ^Node) -> int {
	if t == nil do return 0
	return 1 + node_count(t.left) + node_count(t.right)
}

is_a_red_black_tree :: proc(t: ^Node) -> bool {
	return in_order(t) && black_height(t) >= 0
}

main :: proc() {
	// The empty map reads as its default everywhere
	m := create(-1)
	assert(m.default == -1 && m.tree == nil)
	assert(lookup(&m, 7) == -1)
	assert(is_a_red_black_tree(m.tree))

	// 100 pairs written in a scattered order
	for i in 0..<100 do replace(&m, i * 37 % 100, i)
	assert(m.default == -1 && is_a_red_black_tree(m.tree))
	assert(node_count(m.tree) == 100)
	for i in 0..<100 do assert(lookup(&m, i * 37 % 100) == i)
	assert(lookup(&m, 100) == -1)
	fmt.println("100 pairs: black height", black_height(m.tree), "of", node_count(m.tree), "nodes")

	// Writing a key again keeps one node and takes the new value
	before := node_count(m.tree)
	replace(&m, 0, 1234)
	assert(lookup(&m, 0) == 1234 && node_count(m.tree) == before && is_a_red_black_tree(m.tree))

	// Removing is writing the default over the key, as the source says
	remove(&m, 0)
	assert(lookup(&m, 0) == -1 && is_a_red_black_tree(m.tree) && node_count(m.tree) == before)

	// Keys in ascending order put a rotation in the way, and the black heights still come out right: 1, 2, 3
	t: ^Node
	for i in 1..=3 do t = add(t, i, i * 10)
	assert(in_order(t) && black_height(t) >= 0 && node_count(t) == 3)

	// `insert` can leave a red root, which is the `almost_rbtree` of the source; `add` is what makes it black again
	after_insert := insert(t, 4, 40)
	assert(after_insert != nil && in_order(after_insert) && node_count(after_insert) == 4)
	assert(after_insert.color == .Red || black_height(after_insert) >= 0)

	// 1000 keys is still a red-black tree, and every one of them is found
	big := create(0)
	for i in 0..<1000 do replace(&big, i, i * i)
	assert(is_a_red_black_tree(big.tree) && node_count(big.tree) == 1000)
	for i in 0..<1000 do assert(lookup(&big, i) == i * i)
	fmt.println("1000 pairs: black height", black_height(big.tree), "of", node_count(big.tree), "nodes")
	fmt.println("vacid_0_red_black_trees: all assertions hold")
}
