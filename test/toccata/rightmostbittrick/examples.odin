package rightmostbittrick

import "core:fmt"

// odin run test/toccata/rightmostbittrick
main :: proc() {
	for i in 0..<64 {
		bit := u64(1) << uint(i)
		for word in ([2]u64{bit, max(u64) << uint(i)}) {
			isolated, at := rightmost_bit_trick(word)
			assert(isolated == bit && at == i)
		}
	}
	// 0b101100 = 44, lowest set bit at position 2, x & -x = 4
	x: u64 = 0b101100
	pos := rightmost_position_set(x)
	fmt.println("rightmost_position_set(44) =", pos)
	assert(pos == 2)

	result, p := rightmost_bit_trick(x)
	fmt.println("rightmost_bit_trick(44) =", result, "at", p)
	assert(result == 4)
	assert(p == 2)

	// A power of two: the trick returns the number itself
	y: u64 = 16
	r2, p2 := rightmost_bit_trick(y)
	assert(r2 == 16)
	assert(p2 == 4)
}
