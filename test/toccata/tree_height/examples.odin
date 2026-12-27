package tree_height

import "core:fmt"

// odin run test/toccata/tree_height
main :: proc() {
	node :: proc(left, right: ^Tree(int)) -> ^Tree(int) { return new_clone(Tree(int){left = left, right = right}) }
	leaf := node(nil, nil)
	t := node(node(leaf, nil), node(nil, node(node(nil, leaf), nil)))
	fmt.println(height_by_loop(t), height_by_stack(t), height_in_little_space(t))
	assert(height_by_loop(t) == 5 && height_by_stack(t) == 5 && height_in_little_space(t) == 5)
	assert(height_by_loop((^Tree(int))(nil)) == 0)
}
