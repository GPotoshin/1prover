package tree_max

import "core:fmt"

// The greatest value in a binary tree: the value at the top or one from below it, which is an
// induction on the tree.
// odin run test/toccata/tree_max
main :: proc() {
	node :: proc(left: ^Tree, value: int, right: ^Tree) -> ^Tree {
		return new_clone(Tree{left = left, value = value, right = right})
	}
	is_in :: proc(t: ^Tree, x: int) -> bool {
		return t != nil && (t.value == x || is_in(t.left, x) || is_in(t.right, x))
	}

	leaf := node(nil, 7, nil)
	t := node(node(leaf, 3, nil), 5, node(nil, 11, node(nil, 9, nil)))
	fmt.println(maximum(t))
	assert(maximum(t) == 11)
	// the answer is one of the values in the tree, and none of them is greater
	assert(is_in(t, maximum(t)))
	assert(maximum(t) >= 9 && maximum(t) >= 7 && maximum(t) >= 5)

	// the top can be the greatest one itself
	assert(maximum(node(nil, 42, nil)) == 42)
	// a chain that goes down to the left
	assert(maximum(node(node(node(nil, 2, nil), 1, nil), 0, nil)) == 2)
	// and the smallest number a tree can hold
	assert(maximum(node(nil, min(int), nil)) == min(int))
}
