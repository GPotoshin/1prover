package average_s

import "core:fmt"

// odin run test/boldo/average_s
main :: proc() {
	fmt.println(average(1, 3), average(-1, -3), average(-1, 3))
	assert(average(-1, 3) == 1)
}
