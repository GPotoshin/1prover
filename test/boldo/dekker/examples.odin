package dekker

import "core:fmt"

// odin run test/boldo/dekker
main :: proc() {
	x := 1.0/3.0
	y := 7.0
	xy := x*y
	err := dekker(x, y, xy)
	fmt.println("x*y =", xy, " the error that Dekker finds =", err, " x*y + err =", xy + err)
	assert(err == 0 || xy + err == x*y)
}
