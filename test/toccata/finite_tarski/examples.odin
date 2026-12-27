package finite_tarski

import "core:fmt"

// odin run test/toccata/finite_tarski
main :: proc() {
	// A monotone map on the chain 0..5: f = [0, 1, 3, 3, 4, 5]
	// f(0)=0 is already a fixpoint; the least fixpoint reachable from 0 is 0.
	f := [?]int{0, 1, 3, 3, 4, 5}
	x := least_fix_point(f[:])
	fmt.println("least_fix_point =", x)
	assert(x == 0)

	// A map where 0 is not a fixpoint: f = [1, 2, 3, 3, 4]
	// 0->1->2->3->3, so the least fixpoint is 3.
	g := [?]int{1, 2, 3, 3, 4}
	y := least_fix_point(g[:])
	fmt.println("least_fix_point(g) =", y)
	assert(y == 3)
	assert(g[y] == y)

	// step_to_fix_point from 0 gives the same answer
	z := step_to_fix_point(g[:], 0)
	assert(z == 3)

	// Identity map: everything is a fixpoint, least is 0
	id := [?]int{0, 1, 2, 3}
	w := least_fix_point(id[:])
	assert(w == 0)
}
