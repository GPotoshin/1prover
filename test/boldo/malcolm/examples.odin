package malcolm

import "core:fmt"

// odin run test/boldo/malcolm
main :: proc() {
	fmt.println("the radix in double precision is", malcolm1())
	assert(malcolm1() == 2)
}
