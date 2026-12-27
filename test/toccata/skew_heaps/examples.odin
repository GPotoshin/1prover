package skew_heaps

import "core:fmt"
import "core:slice"

// odin run test/toccata/skew_heaps
main :: proc() {
	// a few adds, then everything comes out in order
	t: ^Tree
	for x in ([]int{5, 3, 8, 3, 1, 9, 7}) do t = add(x, t)
	before := min(int)
	out: [7]int
	for i in 0 ..< 7 {
		out[i] = get_min(t)
		assert(before <= out[i])
		before = out[i]
		t = remove_min(t)
	}
	fmt.println(out)
	assert(out == [7]int{1, 3, 3, 5, 7, 8, 9})
	assert(t == nil)

	// merge of two heaps
	a := singleton(4)
	b := merge(singleton(2), singleton(6))
	assert(get_min(merge(a, b)) == 2)

	// heapsort
	for xs in ([][]int{{}, {1}, {2, 1}, {5, 5, 5}, {3, 1, 4, 1, 5, 9, 2, 6}}) {
		ys := slice.clone(xs)
		heapsort(ys)
		fmt.println(ys)
		assert(len(ys) == len(xs))
		for i in 1 ..< len(ys) do assert(ys[i - 1] <= ys[i])
		expected := slice.clone(xs)
		slice.sort(expected)
		assert(slice.equal(ys, expected))
	}
}
