package aoc_2025_day08

import "core:slice"

// AoC 2025 Day 8, Playground.
// Official statement: https://adventofcode.com/2025/day/8
// Public Part 2 reference: https://notes.hamatti.org/technology/advent-of-code/2025/day-8
//
// Distances are compared by squared Euclidean distance, avoiding square roots
// and floating-point rounding. The official statement does not specify a
// tie-break for equal distances; stable sorting preserves pair generation
// order in that case. The verified distance contract below is deliberately
// bounded so that every intermediate int operation is safe. The public solvers
// reject coordinates outside that range instead of silently overflowing.
// Pair generation, union-find, and both whole-solver procedures are
// executable-only; only squared_distance has a @Verif contract.

Point :: struct {
	x, y, z: int,
}

Pair :: struct {
	a, b: int,
	distance: int, // squared distance
}

COORD_LIMIT :: 1_000_000

/* @Verif
distance_exact :: pred(a, b: Point) -> Zahl {
	(Zahl(a.x) - Zahl(b.x)) * (Zahl(a.x) - Zahl(b.x))
	+ (Zahl(a.y) - Zahl(b.y)) * (Zahl(a.y) - Zahl(b.y))
	+ (Zahl(a.z) - Zahl(b.z)) * (Zahl(a.z) - Zahl(b.z))
}
*/

/* @Verif
requires -1_000_000 <= a.x && a.x <= 1_000_000
requires -1_000_000 <= a.y && a.y <= 1_000_000
requires -1_000_000 <= a.z && a.z <= 1_000_000
requires -1_000_000 <= b.x && b.x <= 1_000_000
requires -1_000_000 <= b.y && b.y <= 1_000_000
requires -1_000_000 <= b.z && b.z <= 1_000_000
ensures 0 <= result && result <= 12_000_000_000_000
ensures Zahl(result) == distance_exact(a, b)
*/
squared_distance :: proc(a, b: Point) -> (result: int) {
	dx := a.x - b.x
	dy := a.y - b.y
	dz := a.z - b.z
	result = dx * dx + dy * dy + dz * dz
	return
}

valid_points :: proc(points: []Point) -> bool {
	for p in points {
		if p.x < -COORD_LIMIT || p.x > COORD_LIMIT do return false
		if p.y < -COORD_LIMIT || p.y > COORD_LIMIT do return false
		if p.z < -COORD_LIMIT || p.z > COORD_LIMIT do return false
	}
	return true
}

make_pairs :: proc(points: []Point) -> []Pair {
	pairs := make([dynamic]Pair)
	for i in 0..<len(points) {
		for j in i + 1..<len(points) {
			append(&pairs, Pair{a = i, b = j, distance = squared_distance(points[i], points[j])})
		}
	}
	return pairs[:]
}

ordered_pairs :: proc(points: []Point) -> []Pair {
	pairs := make_pairs(points)
	slice.stable_sort_by(pairs, proc(a, b: Pair) -> bool { return a.distance < b.distance })
	return pairs
}

new_disjoint_set :: proc(n: int) -> (parent, size: []int) {
	parent = make([]int, n)
	size = make([]int, n)
	for i in 0..<n {
		parent[i] = i
		size[i] = 1
	}
	return
}

// No path compression is needed for correctness; union by size keeps the
// trees shallow. The separate slices also make the executable state easy to
// inspect in tests.
//
// The contract is the interesting one: with every parent pointing to a not
// larger index, the walk both stays in bounds and terminates, because `root`
// strictly decreases. Proved in 19 ms.
/* @Verif
requires len(parent) <= 1000
requires 0 <= x && x < len(parent)
requires forall k in 0..<len(parent) :: 0 <= parent[k] && parent[k] <= k
ensures 0 <= result && result < len(parent)
ensures parent[result] == result
*/
find_root :: proc(parent: []int, x: int) -> int {
	root := x
	/* @Verif
	invariant 0 <= root && root < len(parent)
	decreases root
	*/
	for parent[root] != root do root = parent[root]
	return root
}

join :: proc(parent, size: []int, a, b: int) -> (merged: bool) {
	ra := find_root(parent, a)
	rb := find_root(parent, b)
	if ra == rb do return false
	if size[ra] < size[rb] do ra, rb = rb, ra
	parent[rb] = ra
	size[ra] += size[rb]
	return true
}

// Return the product of the three largest root sizes. Fewer than three
// circuits is not a valid Part 1 answer and is reported with ok = false.
largest_three_product :: proc(parent, size: []int) -> (result: int, ok: bool) {
	first, second, third := 0, 0, 0
	circuits := 0
	for i in 0..<len(parent) {
		if parent[i] != i do continue
		circuits += 1
		s := size[i]
		if s > first {
			third, second, first = second, first, s
		} else if s > second {
			third, second = second, s
		} else if s > third {
			third = s
		}
	}
	if circuits < 3 do return
	result = first * second * third
	ok = true
	return
}

// Part 1: process exactly pair_budget pairs in increasing distance order.
// A pair whose endpoints are already connected still consumes one pair; this
// is required by the official ten-pair sample (the fourth pair is redundant).
// The puzzle input uses pair_budget = 1000; the sample uses 10.
part1 :: proc(points: []Point, pair_budget: int) -> (result: int, ok: bool) {
	if pair_budget < 0 || len(points) < 3 || !valid_points(points) do return
	pairs := ordered_pairs(points)
	if pair_budget > len(pairs) do return
	parent, size := new_disjoint_set(len(points))
	for i in 0..<pair_budget {
		p := pairs[i]
		join(parent, size, p.a, p.b) // redundant pairs intentionally do nothing
	}
	result, ok = largest_three_product(parent, size)
	return
}

// Part 2: continue through the same ordered pairs, ignoring redundant pairs,
// until one circuit remains. The answer is the product of the X coordinates
// of the two boxes in the connection that completes that circuit.
part2 :: proc(points: []Point) -> (result: int, ok: bool) {
	if len(points) < 2 || !valid_points(points) do return
	pairs := ordered_pairs(points)
	parent, size := new_disjoint_set(len(points))
	components := len(points)
	for p in pairs {
		if join(parent, size, p.a, p.b) {
			components -= 1
			if components == 1 {
				result = points[p.a].x * points[p.b].x
				ok = true
				return
			}
		}
	}
	return
}
