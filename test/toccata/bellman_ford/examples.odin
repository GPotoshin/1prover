package bellman_ford

import "core:fmt"

// odin run test/toccata/bellman_ford
main :: proc() {
	roads := []Edge{{0, 1, 4}, {0, 2, 1}, {2, 1, 2}, {1, 3, -5}, {3, 2, 6}}
	distances, ok := bellman_ford(roads, 5, 0) // nothing goes to 4
	fmt.println(distances, ok)
	assert(ok && distances[0] == 0 && distances[1] == 3 && distances[2] == 1 && distances[3] == -2 && distances[4] == FAR)

	in_a_circle := []Edge{{0, 1, 1}, {1, 2, -3}, {2, 1, 2}}
	_, ok = bellman_ford(in_a_circle, 3, 0)
	assert(!ok)
	_, ok = bellman_ford(in_a_circle, 4, 3) // the circle can't be reached from 3
	assert(ok)
}
