package mergesort_array

import "core:fmt"

// odin run test/toccata/mergesort_array
main :: proc() {
	src := [?]int{5, 2, 8, 1, 9, 1, 3}

	a := src
	top_down_mergesort(a[:])
	fmt.println("top_down:", a)
	assert(a == [7]int{1, 1, 2, 3, 5, 8, 9})

	b := src
	bottom_up_mergesort(b[:])
	fmt.println("bottom_up:", b)
	assert(b == a)

	c := src
	natural_mergesort(c[:])
	fmt.println("natural:", c)
	assert(c == a)

	// merge takes two sorted halves of the same buffer and interleaves them
	tmp := [8]int{1, 4, 9, 12, 2, 3, 10, 11}
	out: [8]int
	merge(tmp[:], out[:], 0, 4, 8)
	fmt.println("merge:", out)
	assert(out == [8]int{1, 2, 3, 4, 9, 10, 11, 12})

	// the ends of the array are left alone by merge
	tmp2 := [8]int{1, 4, 9, 12, 2, 3, 10, 11}
	out2 := [8]int{-1, -1, -1, -1, -1, -1, -1, -1}
	merge(tmp2[:], out2[:], 1, 4, 7)
	assert(out2[0] == -1 && out2[7] == -1)

	// find_run stops at the first descent
	run := [6]int{1, 3, 5, 2, 4, 6}
	assert(find_run(run[:], 0) == 3)
	assert(find_run(run[:], 3) == 6)
}
