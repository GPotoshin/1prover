package eps_line2

import "core:fmt"

// odin run test/boldo/eps_line2
main :: proc() {
	fmt.println(sign(0.5, -1, 1), sign(2, -1, 1), sign(-2, -1, 1))
	fmt.println("eps_line(1, 0, 0, 1) =", eps_line(1, 0, 0, 1))
	assert(sign(0.5, -1, 1) == 0 && sign(2, -1, 1) == 1 && sign(-2, -1, 1) == -1)
}
