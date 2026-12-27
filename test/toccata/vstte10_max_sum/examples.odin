package vstte10_max_sum

import "core:fmt"

// odin run test/toccata/vstte10_max_sum
main :: proc() {
	// The test case from the Why3 program: sum 45, maximum 10
	a := [?]int{9, 5, 0, 2, 7, 3, 2, 1, 10, 6}
	s, m := max_sum(a[:], len(a))
	assert(s == 45)
	assert(m == 10)

	b := [?]int{0, 0, 0}
	s2, m2 := max_sum(b[:], len(b))
	assert(s2 == 0 && m2 == 0)

	c := [?]int{4}
	s3, m3 := max_sum(c[:], 1)
	assert(s3 == 4 && m3 == 4)

	fmt.println("vstte10_max_sum:", s, m)
}
