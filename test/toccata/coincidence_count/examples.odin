package coincidence_count

import "core:fmt"

// odin run test/toccata/coincidence_count
main :: proc() {
	n := coincidence_count([]int{1, 3, 4, 7, 9}, []int{0, 3, 5, 7, 8, 9})
	fmt.println(n)
	assert(n == 3)
	assert(coincidence_count([]int{}, []int{1}) == 0)
}
