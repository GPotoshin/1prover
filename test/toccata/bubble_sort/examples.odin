package bubble_sort

import "core:fmt"

// odin run test/toccata/bubble_sort
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 1}
	b := a
	bubble_sort(b[:])
	fmt.println(b)
	assert(b == [6]int{1, 1, 2, 5, 8, 9})
}
