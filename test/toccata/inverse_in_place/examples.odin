package inverse_in_place

import "core:fmt"

// odin run test/toccata/inverse_in_place
main :: proc() {
	// The two tests of the original's Harness: the cycles (0 2) (1), which is its own inverse, and (0 1 2), whose
	// inverse is (0 2 1).
	one := [?]int{2, 1, 0}
	inverse_in_place(one[:])
	fmt.println(one)
	assert(one == [3]int{2, 1, 0})

	two := [?]int{1, 2, 0}
	inverse_in_place(two[:])
	fmt.println(two)
	assert(two == [3]int{2, 0, 1})

	// Whatever the permutation, applying it and then its inverse is the identity.
	perm := [?]int{3, 0, 4, 1, 2}
	original := perm
	inverse := perm
	inverse_in_place(inverse[:])
	for i in 0 ..< len(original) {
		assert(inverse[original[i]] == i)
		assert(original[inverse[i]] == i)
	}
	fmt.println(original, inverse)
}
