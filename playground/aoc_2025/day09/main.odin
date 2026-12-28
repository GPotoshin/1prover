package aoc_2025_day09

import "core:fmt"

main :: proc() {
	// Official AoC 2025 day 9 sample.
	sample := []Point{
		{7, 1}, {11, 1}, {11, 7}, {9, 7},
		{9, 5}, {2, 5}, {2, 3}, {7, 3},
	}
	assert(largest_part1(sample) == 50)
	assert(largest_part2(sample) == 24)

	// Inclusive tile counts and thin rectangles.
	assert(rectangle_area(Point{2, 5}, Point{9, 7}) == 24)
	assert(rectangle_area(Point{7, 3}, Point{2, 3}) == 6)
	assert(rectangle_area(Point{4, 4}, Point{4, 4}) == 1)

	// Empty and singleton inputs have no pair of opposite corners.
	assert(largest_part1([]Point{}) == 0)
	assert(largest_part1([]Point{{1, 2}}) == 0)
	assert(largest_part2([]Point{}) == 0)
	assert(largest_part2([]Point{{1, 2}}) == 0)

	// A square's full rectangle is valid in both parts.
	square := []Point{{0, 0}, {4, 0}, {4, 4}, {0, 4}}
	assert(largest_part1(square) == 25)
	assert(largest_part2(square) == 25)

	// A concave orthogonal polygon rejects the rectangle that would include
	// the missing upper-right quadrant; the best valid area is 15.
	concave := []Point{{0, 0}, {4, 0}, {4, 2}, {2, 2}, {2, 4}, {0, 4}}
	assert(largest_part1(concave) == 25)
	assert(largest_part2(concave) == 15)

	// Narrow corridors are tile-based, not continuous-Euclidean tests: all
	// integer tile centres in this small rectangle are red or green even
	// though a polygon edge passes between adjacent rows.
	narrow := []Point{
		{1, 3}, {-1, 3}, {-1, 2}, {-3, 2}, {-3, 3}, {-4, 3},
		{-4, 1}, {-3, 1}, {-3, 0}, {1, 0},
	}
	assert(rectangle_inside_polygon(rect_from_points(Point{1, 3}, Point{-1, 2}), narrow))
	assert(largest_part2(narrow) == 15)

	// Exact doubled-coordinate point tests, including boundary and outside.
	assert(point_in_polygon_scaled(square, 0, 0))
	assert(point_in_polygon_scaled(square, 4, 4))
	assert(!point_in_polygon_scaled(square, 10, 10))

	fmt.println("day09: all executable tests passed")
}
