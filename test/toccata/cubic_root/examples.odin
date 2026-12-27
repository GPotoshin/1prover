package cubic_root

import "core:fmt"

// odin run test/toccata/cubic_root
//
// The contract of the original is cube(result - 1) <= x < cube(result), which is the smallest b with x < b^3: on a
// perfect cube it is the root plus one, and for 0 it is 1.
main :: proc() {
	assert(cubic_root(0) == 1)
	assert(cubic_root(1) == 2)
	assert(cubic_root(7) == 2)
	assert(cubic_root(8) == 3)
	assert(cubic_root(26) == 3)
	assert(cubic_root(27) == 4)
	assert(cubic_root(63) == 4)
	assert(cubic_root(64) == 5)
	fmt.println(cubic_root(1_000_000))
	assert(cubic_root(1_000_000) == 101)
	assert(cubic_root(999_999) == 100)
}
