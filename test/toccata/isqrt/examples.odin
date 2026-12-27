package isqrt

import "core:fmt"

// odin run test/toccata/isqrt
main :: proc() {
	// Both implementations agree, and 16 is a square while 17 is one past one.
	for x in 0 ..< 21 {
		v := x
		assert(isqrt(v) == isqrt_by_newton(v))
	}
	assert(isqrt(17) == 4)
	assert(isqrt(16) == 4)
	assert(isqrt(0) == 0)
	assert(isqrt_by_newton(17) == 4)
	fmt.println(isqrt(1_000_000), isqrt_by_newton(1_000_000))
	assert(isqrt(1_000_000) == 1000)
	assert(isqrt_by_newton(1_000_000) == 1000)
	assert(isqrt(999_999) == 999)
	assert(isqrt_by_newton(999_999) == 999)
}
