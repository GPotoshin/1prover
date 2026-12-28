package aoc_2025_day04

import "core:fmt"

main :: proc() {
	sample_text := "..@@.@@@@.\n@@@.@.@.@@\n@@@@@.@.@@\n@.@@@@..@.\n@@.@@@@.@@\n.@@@@@@@.@\n.@.@.@.@@@\n@.@@@.@@@@\n.@@@@@@@@.\n@.@.@@@.@.\n"
	sample_storage: [100]u8
	sample_scratch: [100]bool
	cells, rows, cols, ok := parse_grid(sample_text, sample_storage[:])
	assert(ok && rows == 10 && cols == 10)

	// Official part-1 sample: 13 initially accessible rolls.
	assert(count_accessible(cells, rows, cols) == 13)
	fmt.println("day04 official sample part 1:", count_accessible(cells, rows, cols))

	// Official part-2 sample: iterative removal exposes 43 rolls in total.
	removed := remove_all(cells, rows, cols, sample_scratch[:])
	assert(removed == 43)
	assert(count_accessible(cells, rows, cols) == 0)
	fmt.println("day04 official sample part 2:", removed)

	// A full 3x3 block has four accessible corners initially. Removing those
	// corners exposes the four edge rolls, and then the center roll.
	block_cells := [9]u8{'@', '@', '@', '@', '@', '@', '@', '@', '@'}
	block_scratch: [9]bool
	assert(count_accessible(block_cells[:], 3, 3) == 4)
	assert(remove_all(block_cells[:], 3, 3, block_scratch[:]) == 9)
	assert(count_accessible(block_cells[:], 3, 3) == 0)

	// Boundary and empty-grid cases.
	one_cell := [1]u8{'@'}
	one_scratch: [1]bool
	assert(count_accessible(one_cell[:], 1, 1) == 1)
	assert(remove_all(one_cell[:], 1, 1, one_scratch[:]) == 1)
	empty_storage: [1]u8
	empty_scratch: [1]bool
	empty_cells, empty_rows, empty_cols, empty_ok := parse_grid("", empty_storage[:])
	assert(empty_ok && empty_rows == 0 && empty_cols == 0 && len(empty_cells) == 0)
	assert(count_accessible(empty_cells, empty_rows, empty_cols) == 0)
	assert(remove_all(empty_cells, empty_rows, empty_cols, empty_scratch[:]) == 0)

	// Parser rejection cases are executable checks, not puzzle requirements.
	parse_storage: [16]u8
	_, _, _, ragged_ok := parse_grid("..@\n@", parse_storage[:])
	assert(!ragged_ok)
	_, _, _, bad_char_ok := parse_grid(".@x", parse_storage[:])
	assert(!bad_char_ok)

	fmt.println("day04 edge and parser tests: ok")
}
