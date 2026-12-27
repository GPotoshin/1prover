package warshall_algorithm

import "core:fmt"

// odin run test/toccata/warshall_algorithm
main :: proc() {
	// A cycle 0 -> 1 -> 2 -> 0 and a vertex 3 that nothing touches.
	n := 4
	m := make([]bool, n * n)
	m[0*n+1] = true
	m[1*n+2] = true
	m[2*n+0] = true
	t := make([]bool, n * n)
	transitive_closure(m, t, n)
	for x in 0..<3 {
		for y in 0..<3 {
			assert(t[x*n+y], "every vertex of the cycle reaches every other")
		}
		assert(!t[3*n+x] && !t[x*n+3], "3 is not on the cycle")
	}
	fmt.println("cycle of three: closed")

	// A chain 0 -> 1 -> 2 -> 3, which needs the loop over the vertices in the middle.
	n = 4
	m = make([]bool, n*n)
	m[0*n+1] = true
	m[1*n+2] = true
	m[2*n+3] = true
	t = make([]bool, n*n)
	transitive_closure(m, t, n)
	assert(t[0*n+3], "0 reaches 3 through 1 and 2")
	assert(!t[3*n+0], "the chain goes one way only")
	assert(!t[0*n+0], "a chain of four has no cycle")
	fmt.println("chain of four: closed")

	// A single vertex, and a graph of one vertex with a loop.
	n = 1
	m = make([]bool, 1)
	t = make([]bool, 1)
	transitive_closure(m, t, n)
	assert(!t[0], "no edge, no path")
	m[0] = true
	transitive_closure(m, t, n)
	assert(t[0], "a loop is a path")
	fmt.println("warshall_algorithm: all assertions hold")
}
