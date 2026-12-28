package aoc_2025_day07

// AoC 2025 Day 7, Laboratories.
// Official statement: https://adventofcode.com/2025/day/7
// Public Part 2 reference: https://rarewood.dev/aoc-2025/day-7
//
// A row is an ASCII string. The simulation starts at S and processes that row
// as empty space; this is equivalent to starting with the beams below S and
// then processing rows 1..<. A split sends multiplicities to the adjacent
// columns in the next row. Active positions are also kept as booleans: two
// timelines arriving together make one Part 1 split, but retain two timelines
// for Part 2. As in the public row-DP reference, branches outside the left or
// right edge are discarded.

/* @Verif
requires len(active) == len(row)
requires len(row) <= 1000
ensures 0 <= result && result <= len(row)
*/
count_row_splits :: proc(active: []bool, row: string) -> (result: int) {
	/* @Verif
	invariant 0 <= i && i <= len(row)
	invariant 0 <= result && result <= i
	decreases len(row) - i
	*/
	for i in 0..<len(row) {
		if active[i] && row[i] == '^' do result += 1
	}
	return
}

/* @Verif
sum_prefix :: pred(a: []int, n: int) -> Zahl {
	decreases n
	0 if n <= 0 else sum_prefix(a, n - 1) + Zahl(a[n - 1])
}
*/

/* @Verif
requires len(a) <= 1000
requires forall k in 0..<len(a) :: 0 <= a[k] && a[k] <= 1_000_000
ensures 0 <= result && result <= 1_000_000_000
ensures Zahl(result) == sum_prefix(a, len(a))
*/
sum_counts :: proc(a: []int) -> (result: int) {
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant 0 <= result && result <= i * 1_000_000
	invariant Zahl(result) == sum_prefix(a, i)
	decreases len(a) - i
	*/
	for i in 0..<len(a) do result += a[i]
	return
}

valid_manifold :: proc(rows: []string) -> bool {
	if len(rows) == 0 || len(rows[0]) == 0 do return false
	width := len(rows[0])
	for row in rows do if len(row) != width do return false
	return true
}

locate_start :: proc(rows: []string) -> (row, col: int, ok: bool) {
	found := false
	for r in 0..<len(rows) {
		for c in 0..<len(rows[r]) {
			if rows[r][c] == 'S' {
				if found do return 0, 0, false
				row, col, found = r, c, true
			}
		}
	}
	return row, col, found
}

// Executable-only full simulation and whole-solver entry point. The local
// contracts above are proved; this procedure intentionally has no @Verif
// contract yet because its unbounded timeline arithmetic and nested row loops
// are not yet discharged. In particular, no proof of sum_counts' bounded
// preconditions is claimed for arbitrary manifolds here.
simulate :: proc(rows: []string, start_row, start_col: int) -> (splits, timelines: int) {
	width := len(rows[0])
	active := make([]bool, width)
	next_active := make([]bool, width)
	ways := make([]int, width)
	next_ways := make([]int, width)
	active[start_col] = true
	ways[start_col] = 1

	for r in start_row..<len(rows) {
		splits += count_row_splits(active, rows[r])
		for c in 0..<width {
			next_active[c] = false
			next_ways[c] = 0
		}
		for c in 0..<width {
			if !active[c] do continue
			n := ways[c]
			if rows[r][c] == '^' {
				if c > 0 {
					next_active[c - 1] = true
					next_ways[c - 1] += n
				}
				if c + 1 < width {
					next_active[c + 1] = true
					next_ways[c + 1] += n
				}
			} else {
				next_active[c] = true
				next_ways[c] += n
			}
		}
		active, next_active = next_active, active
		ways, next_ways = next_ways, ways
	}
	timelines = sum_counts(ways)
	return
}

// Solve both parts of an official-format manifold. Invalid, ragged, empty,
// or ambiguous (not exactly one S) input returns ok = false.
solve :: proc(rows: []string) -> (splits, timelines: int, ok: bool) {
	if !valid_manifold(rows) do return
	start_row, start_col, found := locate_start(rows)
	if !found do return
	splits, timelines = simulate(rows, start_row, start_col)
	ok = true
	return
}
