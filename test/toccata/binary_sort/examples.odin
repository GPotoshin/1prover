package binary_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/binary_sort
main :: proc() {
	for a in ([][]int{{}, {1}, {3, 1, 2}, {5, 5, 1, 9, -3, 5}, {4, 3, 2, 1, 0}}) {
		b := slice.clone(a)
		binary_sort(b)
		fmt.println(b)
		assert(slice.is_sorted(b))
	}
}
