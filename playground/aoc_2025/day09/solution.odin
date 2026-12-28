package aoc_2025_day09

import "core:slice"

// AoC 2025 Day 9, Movie Theater.
// Official statement: https://adventofcode.com/2025/day/9
// Public references used for part 2's polygon rule:
// https://todd.ginsberg.com/post/advent-of-code/2025/day9/
// https://notes.hamatti.org/technology/advent-of-code/2025/day-9
//
// The input to these procedures is the ordered list of red vertices.  A
// rectangle includes its boundary tiles, hence the +1 in each dimension.
// Proved contracts: rectangle_area and largest_part1.  The part 2 geometry
// and search procedures are executable-only.

Point :: struct {
	x, y: int,
}

Rect :: struct {
	left, right: int,
	top, bottom: int,
}

Candidate :: struct {
	a, b: Point,
	area: int,
}

Polygon_Grid :: struct {
	xs: [dynamic]int,
	ys: [dynamic]int,
	bad: []int, // 2D prefix sum of outside samples
}

/* @Verif
area_exact :: pred(a, b: Point) -> Zahl {
	(abs(Zahl(a.x) - Zahl(b.x)) + 1) * (abs(Zahl(a.y) - Zahl(b.y)) + 1)
}
pair_area_exact :: pred(points: []Point, i, j: int) -> Zahl {
	area_exact(points[i], points[j])
}
valid_pair :: pred(n, i, j: int) -> bool { 0 <= i && i < j && j < n }
processed_pair :: pred(i, j, x, y: int) -> bool {
	x < i || (x == i && y < j)
}
is_best_pair :: pred(best: int, points: []Point) -> bool {
	(exists i in 0..<len(points), j in i + 1..<len(points) ::
		Zahl(best) == pair_area_exact(points, i, j))
	&& (forall i in 0..<len(points), j in i + 1..<len(points) ::
		pair_area_exact(points, i, j) <= Zahl(best))
}
*/

// @Verif requires -1_000_000 <= a.x && a.x <= 1_000_000
// @Verif requires -1_000_000 <= a.y && a.y <= 1_000_000
// @Verif requires -1_000_000 <= b.x && b.x <= 1_000_000
// @Verif requires -1_000_000 <= b.y && b.y <= 1_000_000
// @Verif ensures result >= 1
// @Verif ensures Zahl(result) == area_exact(a, b)
rectangle_area :: proc(a, b: Point) -> (result: int) {
	dx := abs(a.x - b.x)
	dy := abs(a.y - b.y)
	result = (dx + 1) * (dy + 1)
	return
}

// The complete part 1 maximum, with explicit witnesses for the best pair.
// Coordinates are bounded so that the machine-int area cannot overflow.
/* @Verif
requires 2 <= len(points) && len(points) <= 100
requires forall k in 0..<len(points) ::
	-1_000_000 <= points[k].x && points[k].x <= 1_000_000 &&
	-1_000_000 <= points[k].y && points[k].y <= 1_000_000
ensures result >= 1
ensures is_best_pair(result, points)
*/
largest_part1 :: proc(points: []Point) -> (result: int) {
	if len(points) < 2 do return 0
	result = 0
	has_best := false
	best_i, best_j := 0, 1
	/* @Verif
	invariant 0 <= i && i <= len(points) - 1
	invariant 0 <= result
	invariant has_best == (i > 0)
	invariant has_best ==> 1 <= result
	invariant forall x in 0..<len(points), y in x + 1..<len(points) ::
		x < i ==> pair_area_exact(points, x, y) <= Zahl(result)
	invariant has_best ==> (valid_pair(len(points), best_i, best_j) &&
		best_i < i && pair_area_exact(points, best_i, best_j) == Zahl(result))
	decreases len(points) - 1 - i
	*/
	for i in 0..<len(points) - 1 {
		/* @Verif
		invariant 0 <= j && j <= len(points)
		invariant 0 <= result
		invariant has_best == (i > 0 || j > i + 1)
		invariant has_best ==> 1 <= result
		invariant forall x in 0..<len(points), y in x + 1..<len(points) ::
			processed_pair(i, j, x, y) ==> pair_area_exact(points, x, y) <= Zahl(result)
		invariant has_best ==> (valid_pair(len(points), best_i, best_j) &&
			processed_pair(i, j, best_i, best_j) &&
			pair_area_exact(points, best_i, best_j) == Zahl(result))
		decreases len(points) - j
		*/
		for j in i + 1..<len(points) {
			value := rectangle_area(points[i], points[j])
			if !has_best || value > result {
				result = value
				best_i = i
				best_j = j
				has_best = true
			}
		}
	}
	return
}

rect_from_points :: proc(a, b: Point) -> (r: Rect) {
	r.left = min(a.x, b.x)
	r.right = max(a.x, b.x)
	r.top = min(a.y, b.y)
	r.bottom = max(a.y, b.y)
	return
}

// Point coordinates are doubled so that integer tile centres are represented
// exactly without floating point.  Boundary points count as inside.
point_on_segment_scaled :: proc(px, py: i64, a, b: Point) -> bool {
	ax, ay := i64(a.x) * 2, i64(a.y) * 2
	bx, by := i64(b.x) * 2, i64(b.y) * 2
	cross := (px - ax) * (by - ay) - (py - ay) * (bx - ax)
	if cross != 0 do return false
	return min(ax, bx) <= px && px <= max(ax, bx) &&
		min(ay, by) <= py && py <= max(ay, by)
}

point_in_polygon_scaled :: proc(vertices: []Point, px, py: i64) -> bool {
	if len(vertices) == 0 do return false
	inside := false
	for i in 0..<len(vertices) {
		a := vertices[i]
		b := vertices[(i + 1) % len(vertices)]
		if point_on_segment_scaled(px, py, a, b) do return true
		ax, ay := i64(a.x) * 2, i64(a.y) * 2
		bx, by := i64(b.x) * 2, i64(b.y) * 2
		if (ay > py) != (by > py) {
			left := (px - ax) * (by - ay)
			right := (bx - ax) * (py - ay)
			if (by > ay && left < right) || (by < ay && left > right) {
				inside = !inside
			}
		}
	}
	return inside
}

append_coordinate :: proc(coords: ^[dynamic]int, value: int) {
	for existing in coords[:] do if existing == value do return
	append(coords, value)
}

// AoC rectangles contain integer tile centres, not a continuous Euclidean
// rectangle.  Sample the integer lattice around every polygon vertex (the
// coordinate and its neighbours), then use a 2D prefix sum to answer rectangle
// queries without enumerating their potentially huge areas.  This is an
// executable geometric construction, not a claimed formal proof.
make_polygon_grid :: proc(vertices: []Point) -> (grid: Polygon_Grid) {
	for p in vertices {
		append_coordinate(&grid.xs, p.x - 1)
		append_coordinate(&grid.xs, p.x)
		append_coordinate(&grid.xs, p.x + 1)
		append_coordinate(&grid.ys, p.y - 1)
		append_coordinate(&grid.ys, p.y)
		append_coordinate(&grid.ys, p.y + 1)
	}
	slice.sort(grid.xs[:])
	slice.sort(grid.ys[:])
	stride := len(grid.ys) + 1
	grid.bad = make([]int, (len(grid.xs) + 1) * stride)
	for x, i in grid.xs {
		for y, j in grid.ys {
			outside := 0
			if !point_in_polygon_scaled(vertices, i64(x) * 2, i64(y) * 2) do outside = 1
			grid.bad[(i + 1) * stride + (j + 1)] = outside +
				grid.bad[i * stride + (j + 1)] + grid.bad[(i + 1) * stride + j] -
				grid.bad[i * stride + j]
		}
	}
	return
}

delete_polygon_grid :: proc(grid: ^Polygon_Grid) {
	delete(grid.xs)
	delete(grid.ys)
	delete(grid.bad)
}

/* @Verif
requires len(a) <= 1000
requires is_sorted(a)
ensures 0 <= result && result <= len(a)
ensures forall i in 0..<result :: a[i] < value
ensures forall i in result..<len(a) :: a[i] >= value
*/
lower_bound :: proc(a: []int, value: int) -> int {
	lo, hi := 0, len(a)
	for lo < hi {
		mid := (lo + hi) / 2
		if a[mid] < value {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

/* @Verif
requires len(a) <= 1000
requires is_sorted(a)
ensures 0 <= result && result <= len(a)
ensures forall i in 0..<result :: a[i] <= value
ensures forall i in result..<len(a) :: a[i] > value
*/
upper_bound :: proc(a: []int, value: int) -> int {
	lo, hi := 0, len(a)
	for lo < hi {
		mid := (lo + hi) / 2
		if a[mid] <= value {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

grid_contains :: proc(grid: ^Polygon_Grid, r: Rect) -> bool {
	if len(grid.xs) == 0 || len(grid.ys) == 0 do return false
	i0 := lower_bound(grid.xs[:], r.left)
	i1 := upper_bound(grid.xs[:], r.right) - 1
	j0 := lower_bound(grid.ys[:], r.top)
	j1 := upper_bound(grid.ys[:], r.bottom) - 1
	if i0 > i1 || j0 > j1 do return false
	stride := len(grid.ys) + 1
	outside := grid.bad[(i1 + 1) * stride + (j1 + 1)] -
		grid.bad[i0 * stride + (j1 + 1)] - grid.bad[(i1 + 1) * stride + j0] +
		grid.bad[i0 * stride + j0]
	return outside == 0
}

rectangle_inside_polygon :: proc(r: Rect, vertices: []Point) -> bool {
	if len(vertices) < 3 do return false
	grid := make_polygon_grid(vertices)
	defer delete_polygon_grid(&grid)
	return grid_contains(&grid, r)
}

candidate_less :: proc(a, b: Candidate) -> bool {
	return a.area > b.area
}

// Part 2: inspect candidates from largest to smallest and stop at the first
// rectangle contained in the red/green polygon.  This is deliberately an
// executable algorithm; its dynamic-array and geometry contracts are not
// claimed as proved.
largest_part2 :: proc(vertices: []Point) -> int {
	if len(vertices) < 3 do return 0
	grid := make_polygon_grid(vertices)
	defer delete_polygon_grid(&grid)
	candidates := make([dynamic]Candidate, 0)
	defer delete(candidates)
	for i in 0..<len(vertices) {
		for j in i + 1..<len(vertices) {
			append(&candidates, Candidate{vertices[i], vertices[j], rectangle_area(vertices[i], vertices[j])})
		}
	}
	slice.sort_by(candidates[:], candidate_less)
	for candidate in candidates[:] {
		r := rect_from_points(candidate.a, candidate.b)
		if grid_contains(&grid, r) do return candidate.area
	}
	return 0
}
