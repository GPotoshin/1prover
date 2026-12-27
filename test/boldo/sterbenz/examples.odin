package sterbenz

import "core:fmt"

// odin run test/boldo/sterbenz
main :: proc() {
	fmt.println("sterbenz(1, 1) =", sterbenz(1, 1))
	fmt.println("sterbenz(3, 2) =", sterbenz(3, 2), " sterbenz(1, 1/3) =", sterbenz(1, 1.0/3.0))
	assert(sterbenz(1, 1) == 0)
	assert(sterbenz(3, 2) == 1)
}
