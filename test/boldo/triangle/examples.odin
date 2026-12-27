package triangle

import "core:fmt"

// odin run test/boldo/triangle
main :: proc() {
	fmt.println("3 4 5:", triangle(3, 4, 5), " a needle:", triangle(1, 1, 1e-8))
	assert(abs(triangle(3, 4, 5) - 6) < 1e-12)
}
