package array_max

import "core:fmt"
import "core:slice"

// The Why3 example array_max, challenge 1 of FoVeOOS 2011: the index of a largest element, found by moving the two ends
// of the array towards each other and keeping the larger of the two.
// odin run test/toccata/array_max
main :: proc() {
	for a in ([][]int{{7}, {1, 5}, {5, 1}, {3, 9, 2, 9, 4}, {4, 3, 2, 1}, {-4, -9, -1}}) {
		i := index_of_max(a)
		fmt.println(a, "->", i, "of", a[i])
		assert(0 <= i && i < len(a)) // what comes back is an index
		assert(a[i] == slice.max(a)) // of a largest element
	}
}
