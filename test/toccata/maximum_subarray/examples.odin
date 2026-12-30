package maximum_subarray

import "core:fmt"

// odin run test/toccata/maximum_subarray
main :: proc() {
	// Classic example: maximum subarray of [-2, 1, -3, 4, -1, 2, 1, -5, 4] is [4, -1, 2, 1] = 6
	a := [?]int{-2, 1, -3, 4, -1, 2, 1, -5, 4}

	ms1, lo1, hi1 := algo1(a[:])
	fmt.println("algo1:", ms1, "in [", lo1, ",", hi1, ")")
	assert(ms1 == 6)

	ms2, lo2, hi2 := algo2(a[:])
	assert(ms2 == 6)

	ms3, lo3, hi3 := algo3_top(a[:])
	assert(ms3 == 6)

	ms4, lo4, hi4 := algo4(a[:])
	assert(ms4 == 6)

	ms5 := algo5(a[:])
	assert(ms5 == 6)

	// All negative: the best is the empty subarray (sum 0)
	neg := [?]int{-5, -2, -8}
	msn := algo5(neg[:])
	assert(msn == 0)

	// max_prod: product variant. [2, 3, -2, 4] -> max product 6 (2*3)
	p := [?]int{2, 3, -2, 4}
	mp := max_prod(p[:])
	fmt.println("max_prod([2,3,-2,4]) =", mp)
	assert(mp == 6)

	// [-2, 0, -1] -> every non-empty subarray has product <= 0, but the empty
	// subarray has product 1 (prod returns 1 when lo == hi), so the answer is 1.
	p2 := [?]int{-2, 0, -1}
	assert(max_prod(p2[:]) == 1)

	// The negative suffix becomes the new maximum on the second sign change.
	p3 := [?]int{0, -2, 3, -4, 0}
	assert(max_prod(p3[:]) == 24)
	assert(max_prod(p3[:0]) == 1)
}
