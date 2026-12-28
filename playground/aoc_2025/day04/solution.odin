package aoc_2025_day04

import "core:strings"

// AoC 2025 Day 4, Printing Department.
// Official statement: https://adventofcode.com/2025/day/4
// Public part-2 references:
// https://aoc.just2good.co.uk/2025/4
// https://raw.githubusercontent.com/maneatingape/advent-of-code-rust/main/src/year2025/day04.rs
//
// The mathematical core uses a flat row-major []u8 grid containing '@' and
// '.'. The proved contracts are bounded to grids of at most 1000 rows and
// 1000 columns. The full removal simulation is executable-only because its
// mutable grid and repeated-wave state are not yet discharged by fafnir.

/* @Verif
// cell_roll is zero outside the grid as well as for an empty cell. Keeping
// bounds in the predicate makes the eight explicit neighbor terms exact.
cell_roll :: pred(cells: []u8, rows, cols, r, c: int) -> Zahl {
	1 if 0 <= r && r < rows && 0 <= c && c < cols && cells[r * cols + c] == '@' else 0
}
neighbor_exact :: pred(cells: []u8, rows, cols, r, c: int) -> Zahl {
	cell_roll(cells, rows, cols, r - 1, c - 1)
	+ cell_roll(cells, rows, cols, r - 1, c)
	+ cell_roll(cells, rows, cols, r - 1, c + 1)
	+ cell_roll(cells, rows, cols, r, c - 1)
	+ cell_roll(cells, rows, cols, r, c + 1)
	+ cell_roll(cells, rows, cols, r + 1, c - 1)
	+ cell_roll(cells, rows, cols, r + 1, c)
	+ cell_roll(cells, rows, cols, r + 1, c + 1)
}
accessible_exact :: pred(cells: []u8, rows, cols, r, c: int) -> bool {
	cell_roll(cells, rows, cols, r, c) == 1 && neighbor_exact(cells, rows, cols, r, c) < 4
}
*/

/* @Verif
requires 0 <= rows && rows <= 1000
requires 0 <= cols && cols <= 1000
requires len(cells) == rows * cols
ensures result == cell_roll(cells, rows, cols, r, c)
*/
roll_at :: proc(cells: []u8, rows, cols, r, c: int) -> (result: int) {
	if 0 <= r && r < rows && 0 <= c && c < cols && cells[r * cols + c] == '@' do result = 1
	return
}

/* @Verif
requires 0 <= rows && rows <= 1000
requires 0 <= cols && cols <= 1000
requires len(cells) == rows * cols
ensures 0 <= result && result <= 8
ensures Zahl(result) == neighbor_exact(cells, rows, cols, r, c)
*/
neighbor_count :: proc(cells: []u8, rows, cols, r, c: int) -> (result: int) {
	result = roll_at(cells, rows, cols, r - 1, c - 1)
	result += roll_at(cells, rows, cols, r - 1, c)
	result += roll_at(cells, rows, cols, r - 1, c + 1)
	result += roll_at(cells, rows, cols, r, c - 1)
	result += roll_at(cells, rows, cols, r, c + 1)
	result += roll_at(cells, rows, cols, r + 1, c - 1)
	result += roll_at(cells, rows, cols, r + 1, c)
	result += roll_at(cells, rows, cols, r + 1, c + 1)
	return
}

/* @Verif
requires 0 <= rows && rows <= 1000
requires 0 <= cols && cols <= 1000
requires len(cells) == rows * cols
ensures result == accessible_exact(cells, rows, cols, r, c)
*/
accessible :: proc(cells: []u8, rows, cols, r, c: int) -> (result: bool) {
	result = roll_at(cells, rows, cols, r, c) == 1 && neighbor_count(cells, rows, cols, r, c) < 4
	return
}

/* @Verif
requires 0 <= rows && rows <= 1000
requires 0 <= cols && cols <= 1000
requires len(cells) == rows * cols
ensures 0 <= result && result <= rows * cols
*/
count_accessible :: proc(cells: []u8, rows, cols: int) -> (result: int) {
	/* @Verif
	invariant 0 <= r && r <= rows
	invariant 0 <= result && result <= r * cols
	decreases rows - r
	*/
	for r in 0..<rows {
		/* @Verif
		invariant 0 <= c && c <= cols
		invariant 0 <= result && result <= r * cols + c
		decreases cols - c
		*/
		for c in 0..<cols {
			if accessible(cells, rows, cols, r, c) do result += 1
		}
	}
	return
}

// Remove one simultaneous wave. scratch has one entry per grid cell and is
// reset on every call. Marking the whole wave before changing any cell is
// important: rolls exposed by this wave are considered in the next wave.
// This procedure and remove_all are intentionally executable-only.
remove_accessible_wave :: proc(cells: []u8, rows, cols: int, scratch: []bool) -> (removed: int) {
	total := rows * cols
	for i in 0..<total do scratch[i] = false
	for r in 0..<rows {
		for c in 0..<cols {
			index := r * cols + c
			if accessible(cells, rows, cols, r, c) do scratch[index] = true
		}
	}
	for i in 0..<total {
		if scratch[i] {
			cells[i] = '.'
			removed += 1
		}
	}
	return
}

// Part 2: repeatedly remove all currently accessible rolls until a wave is
// empty, and return the total number removed. Each nonempty wave removes at
// least one roll, so the finite grid guarantees termination.
remove_all :: proc(cells: []u8, rows, cols: int, scratch: []bool) -> (result: int) {
	for {
		wave := remove_accessible_wave(cells, rows, cols, scratch)
		if wave == 0 do break
		result += wave
	}
	return
}

// Parse whitespace-separated rectangular rows into caller-provided storage.
// The returned grid borrows storage. Invalid, ragged, or non-@/. input returns
// ok = false; an empty input is a valid 0x0 grid.
parse_grid :: proc(input: string, storage: []u8) -> (cells: []u8, rows, cols: int, ok: bool) {
	lines := strings.fields(input)
	defer delete(lines)
	if len(lines) == 0 do return storage[:0], 0, 0, true
	rows = len(lines)
	cols = len(lines[0])
	if cols == 0 || rows > len(storage) / cols do return nil, 0, 0, false
	for line in lines {
		if len(line) != cols do return nil, 0, 0, false
		for i in 0..<len(line) {
			if line[i] != '.' && line[i] != '@' do return nil, 0, 0, false
		}
	}
	for r in 0..<rows {
		for c in 0..<cols do storage[r * cols + c] = lines[r][c]
	}
	return storage[:rows * cols], rows, cols, true
}
