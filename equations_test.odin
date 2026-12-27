package main

import "core:testing"

@(test)
test_power_modulo_full_width :: proc(t: ^testing.T) {
	// 2^61 is 1 modulo PRIME. Squaring 2^64 before reduction loses all
	// the bits, while reducing first gives 8 * 8. Also test the top bit.
	testing.expect(t, power_modulo(1 << 64, 2) == 64)
	testing.expect(t, power_modulo(1 << 127, 2) == 1024)
	testing.expect(t, power_modulo(max(u128), 0) == 1)
	testing.expect(t, power_modulo(max(u128), 1) == 63)
	testing.expect(t, power_modulo(max(u128), 2) == 3969)
	testing.expect(t, power_modulo(PRIME, max(u128)) == 0)
}
