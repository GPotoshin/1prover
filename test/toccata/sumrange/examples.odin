package sumrange

import "core:fmt"

// odin run test/toccata/sumrange
main :: proc() {
	a := [?]int{1, 2, 3, 4, 5}

	// Simple query: sum of a[1..4) = 2+3+4 = 9
	q := query(a[:], 1, 4)
	fmt.println("query(a, 1, 4) =", q)
	assert(q == 9)

	// Cumulative array
	c := create(a[:])
	fmt.println("cumulative:", c)
	// c = [0, 1, 3, 6, 10, 15]
	assert(len(c) == 6)
	assert(c[0] == 0 && c[1] == 1 && c[5] == 15)

	// Constant-time query from the cumulative array
	qc := query_cumulative(c, a[:], 1, 4)
	assert(qc == 9)

	// Update a[2] = 10, then the cumulative array follows
	update(c, 2, 10, a[:])
	assert(a[2] == 10)
	// New sum of a[0..5) = 1+2+10+4+5 = 22
	assert(c[5] == 22)
	qc2 := query_cumulative(c, a[:], 0, 5)
	assert(qc2 == 22)
	fmt.println("after update, total =", c[5])
}
