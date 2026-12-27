package foveoos11_challenge2

import "core:fmt"

// odin run test/toccata/foveoos11_challenge2
main :: proc() {
	node :: proc(left: ^Tree, value: int, right: ^Tree) -> ^Tree {
		return new_clone(Tree{left = left, value = value, right = right})
	}
	leaf := node(nil, 7, nil)
	t := node(node(leaf, 3, nil), 5, node(nil, 11, node(nil, 9, nil)))
	fmt.println(maximum(t))
	assert(maximum(t) == 11)

	single := node(nil, -4, nil)
	assert(maximum(single) == -4)

	chain := node(node(node(nil, 2, nil), 1, nil), 0, nil)
	assert(maximum(chain) == 2)
}
