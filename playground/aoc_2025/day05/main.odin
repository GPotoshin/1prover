package aoc_2025_day05

import "core:fmt"

main :: proc() {
	sample_ranges := []Range{
		{lo = 3, hi = 5},
		{lo = 10, hi = 14},
		{lo = 16, hi = 20},
		{lo = 12, hi = 18},
	}
	sample_ids := []int{1, 5, 8, 11, 17, 32}
	assert(count_fresh_available(sample_ranges, sample_ids) == 3)

	// The official Part 2 sample is the union 3-5 and 10-20: 3 + 11 = 14.
	part2_ranges := []Range{
		{lo = 3, hi = 5},
		{lo = 10, hi = 14},
		{lo = 16, hi = 20},
		{lo = 12, hi = 18},
	}
	assert(count_fresh_ids(part2_ranges) == 14)

	// Empty inputs and inclusive endpoints.
	assert(count_fresh_available([]Range{}, sample_ids) == 0)
	assert(count_fresh_available(sample_ranges, []int{}) == 0)
	assert(count_fresh_ids([]Range{}) == 0)
	assert(range_contains(Range{lo = 3, hi = 5}, 3))
	assert(range_contains(Range{lo = 3, hi = 5}, 5))
	assert(!range_contains(Range{lo = 3, hi = 5}, 6))
	assert(range_size(Range{lo = 3, hi = 5}) == 3)

	// Nested, duplicate, and adjacent ranges must not double-count the union.
	union_ranges := []Range{
		{lo = 1, hi = 10},
		{lo = 3, hi = 4},
		{lo = 10, hi = 12},
		{lo = 13, hi = 15},
		{lo = 1, hi = 10},
	}
	assert(count_fresh_ids(union_ranges) == 15)
	assert(count_fresh_available(union_ranges, []int{1, 10, 11, 12, 13, 15, 16, 10}) == 7)

	// Parse the official sample, including its blank separator line.
	sample_text := "3-5\n10-14\n16-20\n12-18\n\n1\n5\n8\n11\n17\n32\n"
	db, ok := parse_database(sample_text)
	assert(ok)
	assert(len(db.ranges) == 4)
	assert(len(db.available) == 6)
	assert(count_fresh_available(db.ranges[:], db.available[:]) == 3)
	assert(count_fresh_ids(db.ranges[:]) == 14)

	fmt.println("day05: all sample and edge tests passed")
}
