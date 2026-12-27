package braun_trees

import "core:fmt"

// odin run test/toccata/braun_trees
main :: proc() {
	heap: ^Tree
	for x in ([]int{5, 3, 8, 3, 1, 9, 7}) do heap = add(x, heap)
	heap = replace_min(4, heap)
	before := min(int)
	for n := 7; heap != nil; n -= 1 {
		assert(fast_size(heap) == n)
		least: int
		least, heap = remove_min(heap)
		assert(before <= least)
		before = least
		fmt.print(least, "")
	}
	fmt.println()
}
