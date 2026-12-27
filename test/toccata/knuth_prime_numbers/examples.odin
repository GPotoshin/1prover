package knuth_prime_numbers

import "core:fmt"

// odin run test/toccata/knuth_prime_numbers
main :: proc() {
	p := prime_numbers(10)
	fmt.println("first 10 primes:", p)
	assert(p[0] == 2 && p[1] == 3 && p[2] == 5 && p[3] == 7 && p[4] == 11)
	assert(p[5] == 13 && p[6] == 17 && p[7] == 19 && p[8] == 23 && p[9] == 29)

	// the Why3 `bench` raises when one of these is wrong; here the asserts are the same checks
	t := prime_numbers(100)
	assert(t[0] == 2 && t[99] == 541)
	fmt.println("the 100th prime is", t[99])

	q := prime_numbers(2)
	assert(len(q) == 2 && q[1] == 3)
}
