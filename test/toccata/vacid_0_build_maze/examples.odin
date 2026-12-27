package vacid_0_build_maze

import "core:fmt"

// odin run test/toccata/vacid_0_build_maze
main :: proc() {
	parent := create(5)
	assert(len(parent) == 5)
	for i in 0 ..< 5 do assert(parent[i] == i)

	count := 5
	assert(find(parent, 3) == 3)
	count = union_classes(parent, count, find(parent, 3), find(parent, 4))
	assert(count == 4)
	assert(find(parent, 3) == find(parent, 4))
	assert(find(parent, 3) != find(parent, 2))
	assert(parent[3] == 4 || parent[4] == 3)

	// a 3 by 3 grid has 9 cells, so a perfect maze has 8 edges and one class
	edges := build_maze(3)
	fmt.println("3x3 maze: edges =", edges)
	assert(edges == 8)
	assert(len(create(0)) == 0)
}
