package foveoos11_challenge3

import "core:fmt"

// odin run test/toccata/foveoos11_challenge3
main :: proc() {
	// n = 4: six slots below 4, and 2 and 3 are in there twice.
	a := [?]int{0, 2, 1, 3, 2, 3}
	v1, v2 := two_equal_elements(a[:], 4)
	fmt.println(a, "->", v1, v2)
	assert((v1 == 2 && v2 == 3) || (v1 == 3 && v2 == 2))

	b := [?]int{1, 1, 0, 0}
	w1, w2 := two_equal_elements(b[:], 2)
	fmt.println(b, "->", w1, w2)
	assert((w1 == 0 && w2 == 1) || (w1 == 1 && w2 == 0))

	// n = 3: five slots, and 1 and 2 are in there twice each.
	c := [?]int{2, 1, 0, 2, 1}
	x1, x2 := two_equal_elements(c[:], 3)
	fmt.println(c, "->", x1, x2)
	assert((x1 == 1 && x2 == 2) || (x1 == 2 && x2 == 1))
}
