package sieve

import "core:fmt"

// odin run test/toccata/sieve
main :: proc() {
	// primes below 30
	t := sieve(30)
	fmt.println(t)
	expected := [30]bool{false, false, true, true, false, true, false, true, false, false, false, true, false, true, false, false, false, true, false, true, false, false, false, true, false, false, false, false, false, true}
	assert(len(t) == 30)
	for i in 0 ..< 30 do assert(t[i] == expected[i])

	count := 0
	for b in t do if b do count += 1
	assert(count == 10)

	small := sieve(2)
	assert(len(small) == 2 && !small[0] && !small[1])

	// a hundred: 25 primes below 100
	hundred := sieve(100)
	n := 0
	for b in hundred do if b do n += 1
	assert(n == 25)

	c := []int{41}
	incr(c)
	assert(c[0] == 42)
}
