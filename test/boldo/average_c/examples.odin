package average_c

import "core:fmt"

// odin run test/boldo/average_c
main :: proc() {
	fmt.println(average(1e-300, 1, 3), average(1e300, 1e8, 3e8))
	assert(average(1e300, 1e8, 3e8) == (1e8 + 3e8)/2)
}
