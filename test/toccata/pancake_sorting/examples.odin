package pancake_sorting

import "core:fmt"
import "core:slice"

// odin run test/toccata/pancake_sorting
main :: proc() {
	cases := [][]int{
		{},
		{1},
		{1, 2},
		{3, 1, 2},
		{5, 4, 3, 2, 1},
		{1, 2, 3, 4, 5},
		{2, 7, 1, 7, 0, -3},
	}
	for a in cases {
		want := slice.clone(a)
		defer delete(want)
		slice.reverse_sort(want)
		pancake_sort(a)
		assert(slice.equal(a, want))
	}
	// A single flip of the part from 2 on.
	b := []int{10, 20, 30, 40, 50}
	flip(b, 2)
	assert(slice.equal(b, []int{10, 20, 50, 40, 30}))
	c := []int{9, 1, 8, 2}
	pancake_sort(c)
	fmt.println(c)
	assert(slice.equal(c, []int{9, 8, 2, 1}))
}
