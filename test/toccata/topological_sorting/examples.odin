package topological_sorting

import "core:fmt"

// odin run test/toccata/topological_sorting
main :: proc() {
	// A small DAG: 0 -> 1, 0 -> 2, 1 -> 3, 2 -> 3
	edges := [?]Edge {
		{from = 0, to = 1},
		{from = 0, to = 2},
		{from = 1, to = 3},
		{from = 2, to = 3},
	}
	n := 4
	m := make([]int, n)
	defer delete(m)

	ok := topological_sort(edges[:], m)
	fmt.println("topological_sort ok:", ok, "places:", m)
	assert(ok)
	// Every vertex got a place, and every edge goes from a smaller place to a bigger one
	for v in 0 ..< n do assert(m[v] >= 0)
	for e in edges {
		assert(m[e.from] < m[e.to])
	}

	// The predecessor of 0 has a higher index. Reuse an occupied output.
	backwards := []Edge{{2, 0}, {3, 2}, {3, 1}}
	assert(topological_sort(backwards, m))
	for e in backwards do assert(m[e.from] < m[e.to])

	// A cycle: 0 -> 1 -> 2 -> 0 must fail
	cyc := [?]Edge {
		{from = 0, to = 1},
		{from = 1, to = 2},
		{from = 2, to = 0},
	}
	m2 := make([]int, 3)
	defer delete(m2)
	ok2 := topological_sort(cyc[:], m2)
	fmt.println("cyclic graph ok:", ok2)
	assert(!ok2)
}
