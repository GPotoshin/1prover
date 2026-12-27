package find

import "core:fmt"

// odin run test/toccata/find
main :: proc() {
	// a[0] is not one of Hoare's numbers; a[1 ..< 8] are. f = 4, and a[4] = 6.
	a := [?]int{0, 9, 3, 7, 6, 1, 8, 2}
	b := a
	find(b[:], 4)
	fmt.println(b)
	for p in 1..<4 {
		assert(b[p] <= b[4])
	}
	for q in 4..<8 {
		assert(b[4] <= b[q])
	}

	// Two numbers only: nothing to do.
	two := [?]int{0, 5}
	find(two[:], 1)
	assert(two[1] == 5)

	// A bigger one, the same check on the place f splits the array.
	c := [?]int{0, 12, 5, 33, 8, 21, 3, 17, 9, 2}
	find(c[:], 5)
	fmt.println(c)
	for p in 1..<5 {
		assert(c[p] <= c[5])
	}
	for q in 5..<10 {
		assert(c[5] <= c[q])
	}
}
