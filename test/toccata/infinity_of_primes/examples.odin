package infinity_of_primes

import "core:fmt"

// odin run test/toccata/infinity_of_primes
main :: proc() {
	// 7 has no divisor below it, so prime_factor(7) is 7; 9 gives 3 and 25 gives 5.
	assert(prime_factor(7) == 7)
	assert(prime_factor(9) == 3)
	assert(prime_factor(25) == 5)
	assert(prime_factor(2) == 2)

	// The primes the original finds: 2, 3, 7, 43, then 13 (a factor of the composite 1807), then 3263443.
	six := infinity_of_primes(6)
	defer delete(six)
	fmt.println(six)
	assert(len(six) == 6)
	assert(six[0] == 2 && six[1] == 3 && six[2] == 7 && six[3] == 43 && six[4] == 13 && six[5] == 3263443)

	none := infinity_of_primes(0)
	assert(len(none) == 0)

	three := infinity_of_primes(3)
	defer delete(three)
	fmt.println(three)
	assert(three[0] == 2 && three[1] == 3 && three[2] == 7)
}
