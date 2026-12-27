package mex

import "core:fmt"
import "core:slice"

// odin run test/toccata/mex
main :: proc() {
	cases := [][]int{
		{},
		{0},
		{1},
		{0, 1, 2},
		{1, 2, 3},
		{0, 2, 3},
		{-1, 4, 2},
		{3, 4, 0, 2},
		{0, 1, 1, 3},
	}
	for a in cases {
		original := slice.clone(a)
		defer delete(original)
		got := mex(a)
		assert(got >= 0 && got <= len(a))
		for x in 0..<got do assert(slice.contains(a, x))
		assert(!slice.contains(a, got))
		// The in-place one moves the values around first; it must find the same number in the original.
		moved := slice.clone(original)
		defer delete(moved)
		assert(mex_in_place(moved) == got)
		assert(len(moved) == len(original))
	}
	fmt.println(mex([]int{2, 1, 0}), mex_in_place([]int{2, 1, 0}))
	assert(mex([]int{2, 1, 0}) == 3 && mex_in_place([]int{2, 1, 0}) == 3)
}
