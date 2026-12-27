package array_most_frequent

import "core:fmt"

// odin run test/toccata/array_most_frequent
main :: proc() {
	cases := [][]int{
		{7},
		{1, 1},
		{1, 2},
		{1, 1, 2, 2, 2},
		{0, 0, 0, 1, 2, 2, 9},
		{-3, -3, -1, 0, 0, 0, 5},
	}
	for a in cases {
		got := most_frequent(a)
		best, best_count := a[0], 0
		for x in a {
			n := 0
			for y in a do if y == x do n += 1
			if n > best_count {
				best, best_count = x, n
			}
		}
		assert(got == best)
	}
	fmt.println(most_frequent([]int{1, 1, 2, 2, 2}))
	assert(most_frequent([]int{1, 1, 2, 2, 2}) == 2)
}
