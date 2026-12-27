package binomial_heap

import "core:fmt"

// odin run test/toccata/binomial_heap
main :: proc() {
	a, b: ^Tree
	for x in ([]int{5, 3, 8, 3, 1, 9, 7}) do a = add(x, a)
	for x in ([]int{4, 0, 6}) do b = add(x, b)
	heap := merge(a, b)
	before := min(int)
	for heap != nil {
		least := get_min(heap)
		x: int
		x, heap = remove_min(heap)
		assert(x == least && before <= x)
		before = x
		fmt.print(x, "")
	}
	fmt.println()
	assert(get_min(a) == 1 && get_min(b) == 0) // the old ones are still there
}
