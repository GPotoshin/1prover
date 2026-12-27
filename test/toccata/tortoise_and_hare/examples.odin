package tortoise_and_hare

import "core:fmt"

// odin run test/toccata/tortoise_and_hare
main :: proc() {
	// A chain 0->1->2->3->4->2: mu = 2 (entries 0,1 before the cycle), lambda = 3 (cycle 2->3->4->2)
	next := [?]int{1, 2, 3, 4, 2}
	n := first_meeting_index(next[:])
	fmt.println("first meeting at n =", n)
	assert(n >= 1)

	mu, lambda := tortoise_and_hare(next[:])
	fmt.println("mu =", mu, "lambda =", lambda)
	assert(mu == 2)
	assert(lambda == 3)

	// A pure cycle 0->1->2->0: mu = 0, lambda = 3
	cyc := [?]int{1, 2, 0}
	mu2, lambda2 := tortoise_and_hare(cyc[:])
	fmt.println("pure cycle: mu =", mu2, "lambda =", lambda2)
	assert(mu2 == 0)
	assert(lambda2 == 3)

	// A self-loop 0->0: mu = 0, lambda = 1
	self := [?]int{0}
	mu3, lambda3 := tortoise_and_hare(self[:])
	assert(mu3 == 0)
	assert(lambda3 == 1)
}
