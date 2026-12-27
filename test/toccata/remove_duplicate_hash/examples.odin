package remove_duplicate_hash

import "core:fmt"
import "core:slice"

// odin run test/toccata/remove_duplicate_hash
main :: proc() {
	for a in ([][]int{
		{1},
		{1, 1},
		{1, 2, 1, 3, 2, 1},
		{7, 7, 7, 7},
		{-1, 0, -1, 0, 5},
		{42, 42},
	}) {
		r := remove_duplicate(a)
		fmt.println(a, "->", r)
		assert(len(r) <= len(a))
		for i in 0 ..< len(r) {
			for j in 0 ..< i do assert(r[i] != r[j])
		}
		for x in a {
			found := false
			for y in r do if x == y do found = true
			assert(found)
		}
		for x in r {
			found := false
			for y in a do if x == y do found = true
			assert(found)
		}
	}

	// as many values out as there are distinct values in
	a := []int{3, 1, 4, 1, 5, 9, 2, 6, 5, 3}
	r := remove_duplicate(a)
	uniq := make(map[int]bool)
	for x in a do uniq[x] = true
	assert(len(r) == len(uniq))
	fmt.println(r, len(uniq))
	assert(len(r) == 7)
}
