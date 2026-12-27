package bfs

import "core:fmt"

// The Why3 example bfs: how many edges there are on a shortest path, or -1 when the target cannot be reached. In round r
// everything that is r + 1 edges away gets its number.
// odin run test/toccata/bfs
main :: proc() {
	// 0 -> 1 -> 2 -> 3, with the shortcut 0 -> 3
	e := []Edge{{0, 1}, {1, 2}, {2, 3}, {0, 3}}
	fmt.println("first graph:", bfs(e, 4, 0, 0), bfs(e, 4, 0, 2), bfs(e, 4, 0, 3))
	assert(bfs(e, 4, 0, 0) == 0) // from a vertex to itself
	assert(bfs(e, 4, 0, 1) == 1)
	assert(bfs(e, 4, 0, 2) == 2) // the short way round, not the long one
	assert(bfs(e, 4, 0, 3) == 1) // the shortcut, though 0 -> 1 -> 2 -> 3 is longer
	assert(bfs(e, 4, 3, 0) == -1) // the edges only go one way

	// 0 and 1 only reach each other, 3 has nobody
	round_trip := []Edge{{0, 1}, {1, 0}, {2, 3}}
	fmt.println("second graph:", bfs(round_trip, 4, 0, 1), bfs(round_trip, 4, 1, 0), bfs(round_trip, 4, 0, 2))
	assert(bfs(round_trip, 4, 0, 1) == 1)
	assert(bfs(round_trip, 4, 1, 0) == 1) // back along the other edge
	assert(bfs(round_trip, 4, 0, 2) == -1) // nothing leaves 0 and 1, so nothing else is reached
	assert(bfs(round_trip, 4, 2, 3) == 1)
}
