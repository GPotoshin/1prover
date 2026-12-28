package aoc_2025_day01

import "core:fmt"

main :: proc() {
	sample_text := "L68\nL30\nR48\nL5\nR60\nL55\nL1\nL99\nR14\nL82\n"
	sample, ok := parse_rotations(sample_text)
	assert(ok)
	part1 := count_landings(sample)
	part2 := count_zeroes(sample)
	assert(part1 == 3)
	assert(part2 == 6)
	fmt.println("day01 official sample (part 1, part 2):", part1, part2)

	empty := []Rotation{}
	assert(count_landings(empty) == 0)
	assert(count_zeroes(empty) == 0)

	// A full turn does not change the final position, but it crosses zero twice.
	full_turn := []Rotation{{left = false, clicks = 200}}
	assert(count_landings(full_turn) == 0)
	assert(count_zeroes(full_turn) == 2)

	// Starting on zero is not a new zero: the following left click goes to 99.
	from_zero := []Rotation{
		{left = false, clicks = 50},
		{left = true, clicks = 1},
	}
	assert(count_landings(from_zero) == 1)
	assert(count_zeroes(from_zero) == 1)

	assert(rotate_left(99, 1) == 98)
	assert(rotate_right(99, 1) == 0)
	assert(count_left_zeroes(99, 1) == 0)
	assert(count_left_zeroes(0, 100) == 1)
	assert(count_right_zeroes(0, 100) == 1)
	assert(count_left_zeroes(0, 50) == 0)
	assert(count_right_zeroes(50, 49) == 0)
	assert(count_right_zeroes(50, 50) == 1)

	// A left full turn also counts its intermediate zero crossing.
	left_full_turn := []Rotation{{left = true, clicks = 100}}
	assert(count_landings(left_full_turn) == 0)
	assert(count_zeroes(left_full_turn) == 1)

	parsed_empty, empty_ok := parse_rotations("")
	assert(empty_ok && len(parsed_empty) == 0)
	_, bad_ok := parse_rotation("X12")
	assert(!bad_ok)

	fmt.println("day01 edge and parser tests: ok")
}
