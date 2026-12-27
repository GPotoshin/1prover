package insertion_sort

import "core:fmt"

// odin run test/toccata/insertion_sort
main :: proc() {
	a := [?]int{7, 3, 1, 9, 4, 4, 0}
	b := a
	insertion_sort(b[:])
	fmt.println(b)
	assert(b == [7]int{0, 1, 3, 4, 4, 7, 9})
}
