package euler_sieve

import "core:fmt"

// All primes up to a number, in linear time: every composite is crossed out once, for its smallest
// factor. The run checks the primes that come out against a trial division that knows nothing about
// the sieve.
// odin run test/toccata/euler_sieve
main :: proc() {
	is_prime :: proc(n: int) -> bool {
		if n < 2 do return false
		for d in 2 ..< n do if n % d == 0 do return false
		return true
	}
	is_there :: proc(a: []int, x: int) -> bool {
		for y in a do if y == x do return true
		return false
	}

	for last in ([]int{10, 30, 100}) {
		primes := euler_sieve(last)
		fmt.println(last, primes)
		// what the sieve says is prime, and what trial division says, for every number up to last
		expected := 0
		for n in 0 ..= last do if is_prime(n) do expected += 1
		assert(len(primes) == expected)
		for n in 0 ..= last do assert(is_prime(n) == is_there(primes, n))
		// and in order, without anything twice
		for p, i in primes {
			assert(is_prime(p))
			if i > 0 do assert(primes[i - 1] < p)
		}
	}

	// the ends of the list: 2 is the only even one, and nothing above last is there
	up_to_100 := euler_sieve(100)
	assert(up_to_100[0] == 2 && up_to_100[len(up_to_100) - 1] == 97)
	assert(len(euler_sieve(2)) == 1 && euler_sieve(2)[0] == 2)
}
