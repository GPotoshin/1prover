package aoc_2025_day12

import "core:fmt"

sample :: `0:
###
##.
##.

1:
###
##.
.##

2:
.##
###
##.

3:
##.
###
##.

4:
###
#..
###

5:
###
.#.
###

4x4: 0 0 0 0 2 0
12x5: 1 0 1 0 2 2
12x5: 1 0 1 0 3 2`

check_bool :: proc(name: string, got, want: bool) {
	if got != want {
		fmt.eprintfln("%s: got %v, want %v", name, got, want)
		panic("Day 12 boolean test failed")
	}
	fmt.printfln("PASS %s = %v", name, got)
}

check_int :: proc(name: string, got, want: int) {
	if got != want {
		fmt.eprintfln("%s: got %d, want %d", name, got, want)
		panic("Day 12 integer test failed")
	}
	fmt.printfln("PASS %s = %d", name, got)
}

check_puzzle :: proc(name: string, input: string, want_regions: []bool, want_count: int) {
	p, ok := parse_puzzle(input)
	if !ok do panic("Day 12 sample parsing failed")
	defer free_puzzle(&p)
	if len(p.regions) != len(want_regions) do panic("Day 12 region count mismatch")
	for i in 0..<len(p.regions) {
		check_bool(fmt.tprintf("%s region %d", name, i), region_can_fit(p.shapes, p.regions[i]), want_regions[i])
	}
	check_int(fmt.tprintf("%s total", name), solve_part1(&p), want_count)
}

main :: proc() {
	check_puzzle("official sample", sample, []bool{true, true, false}, 2)

	// Zero presents fit any positive region; two single-cell presents do not
	// fit a one-cell region.
	check_puzzle("empty present list", "0:\n#\n\n1x1: 0", []bool{true}, 1)
	check_puzzle("area rejection", "0:\n#\n\n1x1: 2", []bool{false}, 0)

	// A horizontal three-cell shape fits a vertical region after rotation.
	check_puzzle("rotation", "0:\n###\n\n1x3: 1", []bool{true}, 1)

	// Exercise the generic fallback for a grid larger than one u64 bitboard.
	check_puzzle("large grid fallback", "0:\n#\n\n9x9: 1", []bool{true}, 1)

	// Negative present counts are malformed input, not a packing case.
	_, negative_ok := parse_puzzle("0:\n#\n\n1x1: -1")
	if negative_ok do panic("Day 12 accepted a negative present count")
	fmt.println("PASS negative present count rejected")

	// Check the coordinate transformation used for flipped orientations too.
	shape := Shape{rows = []string{"###", "#.."}, width = 3, height = 2, area = 4}
	x, y := transform_cell(shape, 4, 0, 0)
	check_int("flip x", x, 2)
	check_int("flip y", y, 0)
	w, h := orientation_dimensions(shape, 1)
	check_int("rotation width", w, 2)
	check_int("rotation height", h, 3)

	// The arithmetic helpers have executable large-value checks as well.
	check_int("present area", int(present_area(1_000_000, 1_000_000)), 1_000_000_000_000)
	check_bool("area comparison", area_fits(60, 49), true)
	check_bool("area rejection comparison", area_fits(48, 49), false)

	// Day 12 part 2 is the final star above the tree, not another packing task.
	fmt.println("PASS part 2 requires no additional computation")
}
