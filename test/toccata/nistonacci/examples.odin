package nistonacci

import "core:fmt"

// odin run test/toccata/nistonacci
main :: proc() {
	fmt.println(nistonacci(0), nistonacci(1), nistonacci(2), nistonacci(5))
	assert(nistonacci(0) == 0 && nistonacci(1) == 1 && nistonacci(2) == 2 && nistonacci(5) == 29)
}
