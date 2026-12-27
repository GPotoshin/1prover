package dijkstra

import "core:fmt"

// The Why3 example dijkstra: the shortest distances from one vertex, taking the nearest vertex that is left each time
// and relaxing the edges that leave it. Vertices nothing reaches stay at FAR.
// odin run test/toccata/dijkstra
main :: proc() {
	// 0 -1-> 2, 2 -1-> 1, so 0 -2-> 1, although there is a direct edge 0 -4-> 1
	e := []Edge{{0, 1, 4}, {0, 2, 1}, {2, 1, 1}, {1, 3, 1}}
	d := dijkstra(e, 4, 0)
	fmt.println("from 0:", d)
	assert(d[0] == 0) // the source is at distance 0
	assert(d[2] == 1)
	assert(d[1] == 2) // 1 + 1, not the direct edge of 4
	assert(d[3] == 3) // on top of the shortest way to 1

	// A fifth vertex on no edge is never reached, so it keeps FAR
	lonely := dijkstra(e, 5, 0)
	fmt.println("with a fifth vertex:", lonely[4], "is FAR")
	assert(lonely[4] == FAR)

	// Starting from 3 nothing at all can be reached, not even 3
	none := dijkstra(e, 4, 3)
	assert(none[3] == 0)
	assert(none[0] == FAR && none[1] == FAR && none[2] == FAR)

	// nearest() picks the closest of what is left undone, and -1 when everything is done
	left := []int{5, 2, FAR, 9}
	undone := []bool{false, false, false, false}
	assert(nearest(left, undone) == 1)
	undone[1] = true
	assert(nearest(left, undone) == 0)
	undone[0] = true
	assert(nearest(left, undone) == 3) // FAR is skipped
	undone[3] = true
	assert(nearest(left, undone) == -1) // nothing left
	fmt.println("nearest() walks down to -1 as the vertices are done")
}
