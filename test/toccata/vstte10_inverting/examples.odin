package vstte10_inverting

import "core:fmt"
import "core:slice"

// odin run test/toccata/vstte10_inverting
main :: proc() {
	// The array of the original's test: a[i] is a permutation of 0 ..< 10.
	a := [?]int{9, 3, 8, 2, 7, 4, 0, 1, 5, 6}
	b := inverting2(a[:], 10)
	fmt.println(b)
	assert(slice.equal(b, []int{6, 7, 3, 1, 5, 8, 9, 4, 2, 0}))
	// And every value found works both ways round.
	for v, i in a {
		assert(b[v] == i)
	}

	// The same with the two arrays written by the procedure that takes b.
	c := [?]int{2, 0, 3, 1}
	d: [4]int
	inverting(c[:], d[:], 4)
	fmt.println(d)
	assert(d == [4]int{1, 3, 0, 2})
}
