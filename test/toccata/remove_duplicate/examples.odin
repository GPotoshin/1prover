package remove_duplicate

import "core:fmt"
import "core:slice"

// odin run test/toccata/remove_duplicate
main :: proc() {
	for a in ([][]int{
		{},
		{5},
		{1, 1},
		{1, 2, 1, 3, 2, 1},
		{7, 7, 7, 7},
		{-1, 0, -1, 0, 5},
	}) {
		b := slice.clone(a)
		r := remove_duplicate(b)
		seen := b[:r]
		fmt.println(b, "->", r, seen)
		assert(0 <= r && r <= len(a))
		// nothing repeats in the kept part
		for i in 0 ..< r {
			for j in 0 ..< i do assert(seen[i] != seen[j])
		}
		// every value of the input is still there
		for x in a {
			found := false
			for y in seen do if x == y do found = true
			assert(found)
		}
		// and nothing new appeared
		for x in seen {
			found := false
			for y in a do if x == y do found = true
			assert(found)
		}
	}

	// appears_at on its own
	a := []int{3, 1, 4, 1, 5}
	assert(appears_at(4, a, 5))
	assert(!appears_at(4, a, 2))
	assert(!appears_at(9, a, 5))

	b := []int{2, 1, 2, 3, 1}
	r := remove_duplicate(b)
	fmt.println(b, r)
	assert(r == 3 && b[0] == 2 && b[1] == 1 && b[2] == 3)
}
