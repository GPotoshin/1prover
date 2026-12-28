package aoc_attempt_budget_inference

// Weakness 8: -budget bounds one solver search, not the run. Without written
// invariants the invariant search retries the same obligation, so this 40-line
// procedure took 23.05 s with -budget:5000 and did not finish within 120 s with
// the default budget of 60000. With its two invariants written it takes 5.01 s
// under -budget:5000.
//
// The task is day 4's count_accessible with an exact counting postcondition
// instead of the bounds-only contract the verified version has.
//
//   ./odin-prover playground/aoc_2025/attempts/budget_inference -no-cache -all -jobs:1 -budget:5000

/* @Verif
cell_roll :: pred(cells: []u8, rows, cols, r, c: int) -> Zahl {
	1 if 0 <= r && r < rows && 0 <= c && c < cols && cells[r * cols + c] == '@' else 0
}
neighbor_exact :: pred(cells: []u8, rows, cols, r, c: int) -> Zahl {
	cell_roll(cells, rows, cols, r - 1, c - 1) + cell_roll(cells, rows, cols, r - 1, c)
	+ cell_roll(cells, rows, cols, r - 1, c + 1) + cell_roll(cells, rows, cols, r, c - 1)
	+ cell_roll(cells, rows, cols, r, c + 1) + cell_roll(cells, rows, cols, r + 1, c - 1)
	+ cell_roll(cells, rows, cols, r + 1, c) + cell_roll(cells, rows, cols, r + 1, c + 1)
}
accessible_exact :: pred(cells: []u8, rows, cols, r, c: int) -> bool {
	cell_roll(cells, rows, cols, r, c) == 1 && neighbor_exact(cells, rows, cols, r, c) < 4
}
accessible_count_upto :: pred(cells: []u8, rows, cols, n: int) -> Zahl {
	decreases n
	0 if n <= 0
	else accessible_count_upto(cells, rows, cols, n - 1)
		+ (1 if accessible_exact(cells, rows, cols, (n - 1) / cols, (n - 1) % cols) else 0)
}
*/

/* @Verif
requires 0 <= rows && rows <= 100
requires 0 <= cols && cols <= 100
requires len(cells) == rows * cols
ensures result == cell_roll(cells, rows, cols, r, c)
*/
roll_at :: proc(cells: []u8, rows, cols, r, c: int) -> (result: int) {
	if 0 <= r && r < rows && 0 <= c && c < cols && cells[r * cols + c] == '@' do result = 1
	return
}

/* @Verif
requires 0 <= rows && rows <= 100
requires 0 <= cols && cols <= 100
requires len(cells) == rows * cols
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
requires 0 <= rows && rows <= 100
requires 0 <= cols && cols <= 100
requires len(cells) == rows * cols
ensures result == accessible_exact(cells, rows, cols, r, c)
*/
accessible :: proc(cells: []u8, rows, cols, r, c: int) -> (result: bool) {
	result = roll_at(cells, rows, cols, r, c) == 1 && neighbor_count(cells, rows, cols, r, c) < 4
	return
}

/* @Verif
requires 0 <= rows && rows <= 100
requires 0 <= cols && cols <= 100
requires len(cells) == rows * cols
ensures result >= 0
ensures Zahl(result) == accessible_count_upto(cells, rows, cols, rows * cols)
*/
count_accessible_exact :: proc(cells: []u8, rows, cols: int) -> (result: int) {
	for r in 0..<rows {
		for c in 0..<cols {
			if accessible(cells, rows, cols, r, c) do result += 1
		}
	}
	return
}

main :: proc() {}
