package verifythis_fm2012_treedel

import "core:fmt"

// A node with two children, on the heap.
node :: proc(data: int, left, right: ^Node) -> ^Node {
	n := new(Node)
	n.data = data
	n.left = left
	n.right = right
	return n
}

// The keys of the tree, in order.
in_order :: proc(t: ^Node, out: ^[dynamic]int) {
	if t == nil {
		return
	}
	in_order(t.left, out)
	append(out, t.data)
	in_order(t.right, out)
}

// odin run test/toccata/verifythis_fm2012_treedel
main :: proc() {
	// 5 with left child 3 and right child 8: the smallest key, 3, is the left child.
	t := node(5, node(3, nil, nil), node(8, nil, nil))
	root, m := search_tree_delete_min(t)
	assert(m == 3, "the smallest key is taken out")
	keys: [dynamic]int
	defer delete(keys)
	in_order(root, &keys)
	assert(len(keys) == 2 && keys[0] == 5 && keys[1] == 8)
	fmt.println("took out", m, "and left the keys", keys[:])

	// A tree whose root is its own smallest key: 1 with a right subtree.
	t2 := node(1, nil, node(4, node(3, nil, nil), node(9, nil, nil)))
	root2, m2 := search_tree_delete_min(t2)
	assert(m2 == 1)
	clear(&keys)
	in_order(root2, &keys)
	assert(len(keys) == 3 && keys[0] == 3 && keys[1] == 4 && keys[2] == 9)
	fmt.println("took out", m2, "and left the keys", keys[:])

	// A long left spine: 10 - 9 - 8 - 7, the smallest is at the bottom.
	t3 := node(10, node(9, node(8, node(7, nil, nil), nil), nil), node(20, nil, nil))
	root3, m3 := search_tree_delete_min(t3)
	assert(m3 == 7)
	clear(&keys)
	in_order(root3, &keys)
	assert(len(keys) == 4 && keys[0] == 8 && keys[1] == 9 && keys[2] == 10 && keys[3] == 20)
	fmt.println("took out", m3, "and left the keys", keys[:])
	// The removed node's right subtree becomes its parent's left child.
	replacement := node(4, node(3, nil, nil), nil)
	parent := node(5, node(2, nil, replacement), nil)
	outer := node(8, parent, nil)
	root4, m4 := search_tree_delete_min(outer)
	assert(root4 == outer && m4 == 2 && root4.left == parent && parent.left == replacement)

	fmt.println("verifythis_fm2012_treedel: all assertions hold")
}
