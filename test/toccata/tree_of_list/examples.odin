package tree_of_list

import "core:fmt"

// odin run test/toccata/tree_of_list
main :: proc() {
	show :: proc(t: ^Tree($T)) -> int {
		if t == nil do return 0
		left := show(t.left)
		fmt.print(t.value, "")
		return 1 + max(left, show(t.right))
	}
	list: ^List(int)
	for i := 100; i > 0; i -= 1 do list = new_clone(List(int){i, list})
	height := show(tree_of_list(list, 100))
	fmt.println("\nheight", height)
	assert(height == 7)
}
