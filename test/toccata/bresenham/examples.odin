package bresenham

import "core:fmt"

// odin run test/toccata/bresenham
main :: proc() {
	width, height := 30, 9
	rows := line(width, height)
	for y := height; y >= 0; y -= 1 {
		for row in rows do fmt.print("#" if row == y else ".")
		fmt.println()
	}
	// never more than half a step away
	for row, x in rows do assert(abs(2 * (row * width - x * height)) <= width)
}
