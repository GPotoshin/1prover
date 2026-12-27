package all_distinct

import "core:fmt"

// odin run test/toccata/all_distinct
main :: proc() {
	assert(all_distinct([]int{3, 0, 4, 1}, 5))
	assert(!all_distinct([]int{3, 0, 4, 3}, 5))
	assert(all_distinct([]int{}, 0))
	fmt.println("ok")
}
