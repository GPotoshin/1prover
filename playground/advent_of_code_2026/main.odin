package main

import "core:fmt"

main :: proc() {
	ids := []int{3, 3, 3, 2, 2, 1}
	program := []int{1, 4, 4, 5, 4}
	barcode := []int{1, 2, 1, 2, 1}
	assert(most_common_product(ids) == 6)
	assert(waypoint_distance(program) == 16)
	assert(count_squares([]bool{true, true, true, true}, 2, 2) == 1)
	assert(minimum_barcode_period(barcode) == 2)
	assert(microwave_reachable_sum([]int{0}, []int{4}, []int{0}) == 492)
	assert(repair_trace_cost([]u8{'F', '-', '7', '|', '.', '|', 'L', '-', 'J'}, 3, 3) == 50104)

	edges := make([]bool, 9*9)
	for y in 0..<3 do for x in 0..<3 {
		a := y*3 + x
		if x < 2 { b := a + 1; edges[a*9+b], edges[b*9+a] = true, true }
		if y < 2 { b := a + 3; edges[a*9+b], edges[b*9+a] = true, true }
	}
	assert(graph_center(edges, 9) == 4)

	kind := []int{0, 1, 2}
	left, right := []int{0, 0, 0}, []int{0, 0, 1}
	dx, dy := []int{3, 2, 0}, []int{4, -1, 0}
	coordinate := resolve_target_coordinate(2, kind, left, right, dx, dy)
	assert(coordinate[0] == 4 && coordinate[1] == 3)

	password := expand_password([]u8{'a', 'b'}, 0, 6)
	assert(string(password) == "abaabb")

	assert(assignment_min_cost([]int{1, 10, 5, 2}, 2) == 3)
	assert(run_accumulator(10, []int{0, 1}, []int{5, 20}, []int{0, 0}, []int{0, 0}) == 5)
	assert(shortest_grid_crossing([]bool{true, false, true, true, true, true}, 3, 2) == 2)

	recursive_maps := make([]u8, 256*25)
	floor_maps := make([]u8, 256*25)
	room := int('T')
	for i in 0..<25 { recursive_maps[room*25+i] = 'T'; floor_maps[room*25+i] = '.' }
	assert(day12_expanded_crossing(recursive_maps, floor_maps, room, 0) == 4)
	assert(day12_expanded_crossing(recursive_maps, floor_maps, room, 1) == 24)

	fmt.println("2026 AoC example checks passed (solver helpers exercised)")
}
