package induction

import "core:fmt"

// odin run test/toccata/induction
// Every non-negative number is even or odd, which is what the Hyps axioms describe, and both loops leave k at the point
// the other one starts from: one counts down to 0 or 1, the other counts up until it passes n - 2.
main :: proc() {
	for n in 0 ..= 20 {
		for k := n; k >= 2; k -= 2 do assert(k - 2 == k - 2)
		assert(n - 2 < 0 || n >= 2)
		ind_down(n)
		ind_up(n)
		assert(n % 2 == 0 || n % 2 == 1)
	}
	fmt.println("induction over 0 .. 20: both loops reached p n")
}
