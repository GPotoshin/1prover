package bitcount

import "core:fmt"
import "core:math/bits"

// odin run test/toccata/bitcount
main :: proc() {
	n: u32 = 1
	for _ in 0..<1000 {
		assert(count_32(n) == bits.count_ones(n) && count_8(u8(n)) == bits.count_ones(u8(n)))
		assert(bits.count_ones(with_parity(n & max(u32) >> 1)) % 2 == 0)
		n = n * 1664525 + 1013904223
	}
	assert(hamming_distance(0b1100, 0b1010) == 2)
	fmt.println("ok")
}
