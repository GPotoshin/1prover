package mjrty

import "core:fmt"

// odin run test/toccata/mjrty
main :: proc() {
	winner, found := majority([]string{"A", "C", "A", "B", "A", "A"})
	fmt.println(winner, found)
	assert(winner == "A" && found)
	_, found = majority([]int{1, 2, 1, 2})
	assert(!found)
	_, found = majority([]int{})
	assert(!found)
}
