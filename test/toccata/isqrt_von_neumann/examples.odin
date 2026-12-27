package isqrt_von_neumann

import "core:fmt"

// odin run test/toccata/isqrt_von_neumann
main :: proc() {
	assert(isqrt32(0) == 0)
	assert(isqrt32(1) == 1)
	assert(isqrt32(2) == 1)
	assert(isqrt32(3) == 1)
	assert(isqrt32(4) == 2)
	assert(isqrt32(17) == 4)
	assert(isqrt32(16) == 4)
	fmt.println(isqrt32(1_000_000))
	assert(isqrt32(1_000_000) == 1000)
	assert(isqrt32(999_999) == 999)

	// The largest 32-bit number has a root of 65535, and 65535^2 is the largest square that fits.
	big := isqrt32(max(u32))
	fmt.println(big)
	assert(big == 65535)
	// Every root is right: r^2 <= x < (r+1)^2, checked on the ones above.
	for x in u32(0) ..= u32(1000) {
		r := isqrt32(x)
		assert(u64(r) * u64(r) <= u64(x) && u64(x) < u64(r + 1) * u64(r + 1))
	}
}
