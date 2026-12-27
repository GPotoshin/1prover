package pairing_heap_bin

import "core:fmt"

// odin run test/toccata/pairing_heap_bin
main :: proc() {
	h := empty()
	assert(is_empty(h) && heap_size(h) == 0)
	for x in ([]int{5, 3, 8, 3, 1, 9, 7}) do h = insert(x, h)
	assert(heap_size(h) == 7 && !is_empty(h))
	least, before, rest := find_min(h), min(int), h
	for rest != nil {
		x := find_min(rest)
		rest = delete_min(rest)
		assert(before <= x) // the least values come out sorted
		before = x
		fmt.print(x, "")
	}
	fmt.println()
	assert(find_min(h) == least && heap_size(h) == 7) // nothing was changed, the old heap is still there

	other := insert(4, insert(0, empty()))
	both := merge(h, other)
	assert(find_min(both) == 0 && heap_size(both) == 9)
	assert(find_min(h) == 1 && find_min(other) == 0)
	fmt.println("ok")
}
