package discri

import "core:fmt"

// odin run test/boldo/discri
main :: proc() {
	fmt.println(discriminant(1, 3, 2), " is b*b - a*c = 7")
	assert(discriminant(1, 3, 2) == 7)
}
