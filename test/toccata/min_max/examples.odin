package min_max

import "core:fmt"
import "core:slice"

// odin run test/toccata/min_max
main :: proc() {
	for a in ([][]int{[]int{3}, []int{1, 2}, []int{2, 1}, []int{-5, 0, 7, -5, 3}, []int{4, 4, 4}, []int{9, 8, 7, 6, 5, 4, 3, 2, 1}}) {
		small, big := min_max(a)
		better_small, better_big := better_min_max(a)
		cut_small, cut_big := similar_min_max(a)
		assert(small == better_small && small == cut_small && big == better_big && big == cut_big)
		assert(small == slice.min(a) && big == slice.max(a))
	}
	small, big := min_max([]int{7, -2, 11, 0})
	fmt.println(small, big)
	assert(small == -2 && big == 11)
}
