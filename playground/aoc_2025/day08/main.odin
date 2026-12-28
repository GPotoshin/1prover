package aoc_2025_day08

import "core:fmt"

main :: proc() {
	sample := []Point{
		{162, 817, 812}, {57, 618, 57}, {906, 360, 560}, {592, 479, 940},
		{352, 342, 300}, {466, 668, 158}, {542, 29, 236}, {431, 825, 988},
		{739, 650, 466}, {52, 470, 668}, {216, 146, 977}, {819, 987, 18},
		{117, 168, 530}, {805, 96, 715}, {346, 949, 466}, {970, 615, 88},
		{941, 993, 340}, {862, 61, 35}, {984, 92, 344}, {425, 690, 689},
	}

	// The official example uses ten pairs, including its redundant fourth pair.
	p1, ok := part1(sample, 10)
	assert(ok && p1 == 40)
	p2, part2_ok := part2(sample)
	assert(part2_ok && p2 == 25272) // 216 * 117, the final connecting pair

	assert(squared_distance({0, 0, 0}, {1, 2, 3}) == 14)
	assert(squared_distance({-4, 7, 2}, {-4, 7, 2}) == 0)

	// With no connections, three singleton circuits have product 1.
	three := []Point{{0, 0, 0}, {10, 0, 0}, {0, 10, 0}}
	p1, ok = part1(three, 0)
	assert(ok && p1 == 1)
	// Exhausting all three pairs leaves one circuit, not three.
	p1, ok = part1(three, 3)
	assert(!ok)
	// There are not three circuits to multiply for two boxes.
	p1, ok = part1(sample[:2], 1)
	assert(!ok)
	// A budget cannot exceed the available pair list.
	p1, ok = part1(three, 4)
	assert(!ok)

	// Two boxes are already completed by their only connection.
	two := []Point{{2, 0, 0}, {3, 0, 0}}
	p2, part2_ok = part2(two)
	assert(part2_ok && p2 == 6)
	p2, part2_ok = part2(sample[:1])
	assert(!part2_ok)

	// Redundant joins do not change the circuit size.
	parent, size := new_disjoint_set(3)
	assert(join(parent, size, 0, 1))
	assert(!join(parent, size, 1, 0))
	root := find_root(parent, 0)
	assert(size[root] == 2)

	// Out-of-range coordinates are rejected rather than overflowing distance
	// arithmetic; this is an API guard, not an additional puzzle rule.
	bad := []Point{{COORD_LIMIT + 1, 0, 0}, {0, 0, 0}}
	p2, part2_ok = part2(bad)
	assert(!part2_ok)

	fmt.println("aoc_2025_day08: sample and edge tests passed")
}
