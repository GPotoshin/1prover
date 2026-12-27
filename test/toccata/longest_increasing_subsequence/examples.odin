package longest_increasing_subsequence

import "core:fmt"

// odin run test/toccata/longest_increasing_subsequence
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 3}
	fmt.println("liss =", liss(a[:]))
	assert(liss(a[:]) == 3) // 2, 8, 9 or 2, 3 ... 2, 8, 9

	b := [?]int{1, 2, 3, 4, 5}
	assert(liss(b[:]) == 5)

	c := [?]int{5, 4, 3, 2, 1}
	assert(liss(c[:]) == 1)

	// starting at index 0 of the first array: 5, 8, 9
	assert(liss_from(a[:], 0) == 3)
	// starting at index 4, only itself
	assert(liss_from(a[:], 4) == 1)

	d := [?]int{10}
	assert(liss(d[:]) == 1)
}
