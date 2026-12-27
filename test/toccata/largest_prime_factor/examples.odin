package largest_prime_factor

import "core:fmt"

// Euler problem 3, the number from the problem statement. It is above the bound the verified procedure
// needs for `d * d` (see largest_prime_factor.odin), so it lives here as a runtime check.
solve :: proc(number: int) -> int {
	n := number
	d := 2
	for d * d <= n {
		if n % d == 0 do n /= d
		else do d += 1
	}
	return n
}

// odin run test/toccata/largest_prime_factor
main :: proc() {
	fmt.println("largest prime factor of 13195 =", largest_prime_factor(13195))
	assert(largest_prime_factor(13195) == 29)
	assert(largest_prime_factor(2) == 2)
	assert(largest_prime_factor(97) == 97)

	fmt.println("largest prime factor of 600851475143 =", solve(600851475143))
	assert(solve(600851475143) == 6857)
}
