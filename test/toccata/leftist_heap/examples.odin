package leftist_heap

import "core:fmt"

// odin run test/toccata/leftist_heap
main :: proc() {
	h: ^Tree = nil
	assert(is_empty(h))
	for x in ([]int{5, 3, 8, 1, 9, 2}) {
		h = insert(x, h)
	}
	fmt.println("size:", size_of_heap(h), "min:", find_min(h))
	assert(find_min(h) == 1)
	assert(rank(h) >= 1)

	// popping everything gives the sorted order
	got := make([dynamic]int, context.temp_allocator)
	for !is_empty(h) {
		append(&got, find_min(h))
		h = delete_min(h)
	}
	fmt.println("popped:", got)
	assert(len(got) == 6)
	for i in 1 ..< len(got) do assert(got[i - 1] <= got[i])
	assert(len(got) == 6 && got[0] == 1 && got[5] == 9)

	// merging two heaps keeps every element
	a := insert(4, insert(2, nil))
	b := insert(7, insert(3, nil))
	c := merge(a, b)
	assert(find_min(c) == 2)
	assert(size_of_heap(c) == 4)
}

// `size` is a pred, so the runtime count is a small helper of the same definition
size_of_heap :: proc(t: ^Tree) -> int {
	if t == nil do return 0
	return 1 + size_of_heap(t.left) + size_of_heap(t.right)
}
