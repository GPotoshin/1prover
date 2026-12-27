package rec_lin2

import "core:fmt"

// odin run test/boldo/rec_lin2
main :: proc() {
	fmt.println(comput_seq(1, 1, 10), exact_seq(0, 1, 5), " (should be 5)")
	assert(comput_seq(1, 1, 10) == 1)
	assert(abs(exact_seq(0, 1, 5) - 5) < 1e-9)
}
