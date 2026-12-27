package vacid_0_binary_heaps

import "core:fmt"
import "core:slice"

// odin run test/toccata/vacid_0_binary_heaps
main :: proc() {
	test_harness()

	empty: [0]int
	heap_sort(empty[:])
	assert(empty == [0]int{})

	one := [?]int{5}
	heap_sort(one[:])
	assert(one == [1]int{5})

	// The values of the original's harness, and a few more.
	a := [?]int{42, 13, 42, 1, 7}
	heap_sort(a[:])
	fmt.println(a)
	assert(a == [5]int{1, 7, 13, 42, 42})

	// Against sort from the standard library: same multiset, same order.
	big := [?]int{9, -3, 4, 0, 4, 12, -8, 7}
	want := big
	slice.sort(want[:])
	heap_sort(big[:])
	fmt.println(big)
	assert(big == want)

	// insert keeps the smallest first, and extract_min hands them out in order.
	h: [dynamic]int
	defer delete(h)
	values := [?]int{5, 3, 9, 1}
	for v in values do insert(&h, v)
	assert(h[0] == 1)
	assert(extract_min(&h) == 1)
	assert(extract_min(&h) == 3)
	assert(extract_min(&h) == 5)
	assert(extract_min(&h) == 9)
}
