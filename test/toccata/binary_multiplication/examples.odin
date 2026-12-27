package binary_multiplication

import "core:fmt"

// odin run test/toccata/binary_multiplication
main :: proc() {
	for a in -20..=20 do for b in -20..=20 do assert(multiply(a, b) == a * b)
	fmt.println(multiply(123456789, -987654321), multiply(min(int) + 1, 1))
	assert(multiply(max(int), -1) == -max(int))
}
