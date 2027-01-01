package sudoku

/*
A solver for sudokus, translated from WhyML:
https://toccata.gitlabpages.inria.fr/toccata/gallery/sudoku.en.html

What is proved about solve(), at the end: it always comes to an end, a grid that it finds is a solution of the
given one, and if it finds none then there is no solution.
*/

CELLS :: 81

// The cells are counted row by row. 0 stands for an empty one.
/* @Verif
Grid :: map[int]int

is_grid :: pred(g: []int) {
	len(g) == CELLS && (forall i in 0..<CELLS :: g[i] in 0..=9)
}
*/

// The nine cells start[i] + offsets[0], start[i] + offsets[1], ... are one column, one row or one square, the
// one that the cell i is in.
// @Verif invariant well_formed(it)
Chunks :: struct {
	start: [CELLS]int,
	offsets: [9]int,
}

// A cell is in its own chunk, and in no other one.
/* @Verif
@(opaque)
cell :: func(c: Chunks, i, o: int) -> int {
	c.start[i] + c.offsets[o]
}

well_formed :: pred(c: Chunks) {
	(forall i in 0..<CELLS, o in 0..<9 :: cell(c, i, o) in 0..<CELLS) &&
	(forall i in 0..<CELLS, j in 0..<CELLS, o in 0..<9 :: cell(c, j, o) == i ==> c.start[i] == c.start[j])
}
*/

Sudoku :: struct {
	columns: Chunks,
	rows: Chunks,
	squares: Chunks,
}

// No number from 1 to 9 is there twice among the first n cells of the chunk of i.
/* @Verif
valid_part :: pred(g: Grid, c: Chunks, i, n: int) {
	forall o in 0..<n, p in 0..<n :: o != p && g[cell(c, i, o)] in 1..=9 ==>
		g[cell(c, i, o)] != g[cell(c, i, p)]
}

valid_at :: pred(s: Sudoku, g: Grid, i: int) {
	valid_part(g, s.columns, i, 9) && valid_part(g, s.rows, i, 9) && valid_part(g, s.squares, i, 9)
}

valid_chunks :: pred(g: Grid, c: Chunks, n: int) {
	forall i in 0..<n, o in 0..<9, p in 0..<9 :: o != p && g[cell(c, i, o)] in 1..=9 ==>
		g[cell(c, i, o)] != g[cell(c, i, p)]
}

// for all of the cells before the cell n
valid_up_to :: pred(s: Sudoku, g: Grid, n: int) {
	valid_chunks(g, s.columns, n) && valid_chunks(g, s.rows, n) && valid_chunks(g, s.squares, n)
}

full_up_to :: pred(g: Grid, n: int) {
	forall i in 0..<n :: g[i] in 1..=9
}
*/

// The grid h has all of the numbers of g, is full, and is valid. Its first cell being full follows from that,
// but it is what Z3 recognizes a grid by.
/* @Verif
is_solution :: pred(s: Sudoku, h, g: Grid) {
	h[0] > 0 && (forall i in 0..<CELLS :: g[i] != 0 ==> h[i] == g[i]) && full_up_to(h, CELLS) && valid_up_to(s, h, CELLS)
}
*/

// The usual one with 9 squares.
/* @Verif
@(opaque)
start_of_square :: func(i: Zahl) -> int {
	i / 27 * 27 + i % 9 / 3 * 3
}

in_own_square :: lemma(i, x: Zahl) {
	requires i in 0..<CELLS && (x == 0 || x == 1 || x == 2 || x == 9 || x == 10 || x == 11 || x == 18 || x == 19 || x == 20)
	ensures start_of_square(i) >= 0 && start_of_square(i) + x < CELLS && start_of_square(start_of_square(i) + x) == start_of_square(i)
}

*/
/* @Verif
ensures forall i in 0..<CELLS, o in 0..<9 :: cell(result.columns, i, o) == i % 9 + o * 9
ensures forall i in 0..<CELLS, o in 0..<9 :: cell(result.rows, i, o) == i / 9 * 9 + o
ensures forall i in 0..<CELLS, o in 0..<9 :: cell(result.squares, i, o) == start_of_square(i) + o / 3 * 9 + o % 3
*/
make_classical :: proc() -> Sudoku {
	columns, rows, squares: [CELLS]int
	for i := 0; i < CELLS; i += 1 {
		columns[i] = i % 9
		rows[i] = i / 9 * 9
		squares[i] = i / 27 * 27 + i % 9 / 3 * 3
	}
	offsets := [9]int{0, 1, 2, 9, 10, 11, 18, 19, 20}
	return Sudoku{
		columns = Chunks{columns, [9]int{0, 9, 18, 27, 36, 45, 54, 63, 72}},
		rows = Chunks{rows, [9]int{0, 1, 2, 3, 4, 5, 6, 7, 8}},
		squares = Chunks{squares, offsets},
	}
}

/* @Verif
requires is_grid(g) && i in 0..<CELLS
ensures result == valid_part(g, c, i, 9)
*/
is_chunk_valid :: proc(g: []int, c: Chunks, i: int) -> bool {
	used: [10]bool
	/* @Verif
	invariant forall o in 0..<n :: used[g[cell(c, i, o)]]
	invariant forall k in 1..=9 :: used[k] ==> (exists o in 0..<n :: g[cell(c, i, o)] == k)
	*/
	for n := 0; n < 9; n += 1 {
		// @Verif assert c.start[i] + c.offsets[n] == cell(c, i, n)
		k := g[c.start[i] + c.offsets[n]]
		if k != 0 && used[k] do return false
		used[k] = true
	}
	return true
}

/* @Verif
ensures result == valid_at(s, g, i)
requires is_grid(g) && i in 0..<CELLS
*/
is_valid :: proc(s: Sudoku, g: []int, i: int) -> bool {
	return is_chunk_valid(g, s.columns, i) && is_chunk_valid(g, s.rows, i) && is_chunk_valid(g, s.squares, i)
}

// Only the chunks of i can become wrong when the cell i changes.
/* @Verif
same_but :: pred(g, h: Grid, i: int) {
	forall x in 0..<CELLS :: x != i ==> g[x] == h[x]
}

chunks_stay_valid :: lemma(c: Chunks, g, h: Grid, i: int) {
	requires i in 0..<CELLS && same_but(g, h, i) && valid_chunks(g, c, i) && valid_part(h, c, i, 9)
	ensures valid_chunks(h, c, i + 1)
	assert forall j, o: int :: c.start[i] == c.start[j] ==> cell(c, j, o) == cell(c, i, o)
}

more_is_valid :: lemma(s: Sudoku, g, h: Grid, i: int) {
	requires i in 0..<CELLS && same_but(g, h, i) && valid_up_to(s, g, i) && valid_at(s, h, i)
	use chunks_stay_valid(s.columns, g, h, i)
	use chunks_stay_valid(s.rows, g, h, i)
	use chunks_stay_valid(s.squares, g, h, i)
	ensures valid_up_to(s, h, i + 1)
}

less_is_valid :: lemma(s: Sudoku, g, h: Grid, i: int) {
	requires i in 0..<CELLS && (forall x in 0..<CELLS :: g[x] != 0 ==> h[x] == g[x]) &&
		valid_at(s, h, i)
	ensures valid_at(s, g, i)
}
*/

// Fills the cells from i on so that the grid is a solution, or changes nothing if there is none.
/* @Verif
requires is_grid(g) && i in 0..=CELLS
requires full_up_to(g, i) && valid_up_to(s, g, i)
ensures is_grid(g)
ensures result ==> is_solution(s, g, old(g))
ensures !result ==> (forall x in 0..<CELLS :: g[x] == old(g[x]))
ensures !result ==> (forall h: Grid :: !is_solution(s, h, g))
*/
solve_from :: proc(s: Sudoku, g: []int, i: int) -> bool {
	if i == CELLS do return true
	if g[i] != 0 {
		if !is_valid(s, g, i) do return false
		return solve_from(s, g, i + 1)
	}
	/* @Verif
	invariant same_but(g, old(g), i)
	invariant forall h: Grid :: is_solution(s, h, old(g)) ==> h[i] >= k
	*/
	for k := 1; k <= 9; k += 1 {
		g[i] = k
		if is_valid(s, g, i) {
			// @Verif use more_is_valid(s, old(g), g, i)
			if solve_from(s, g, i + 1) do return true
		}
	}
	g[i] = 0
	return false
}

// Changes the grid into a solution of it, or changes nothing and returns false if there is none.
/* @Verif
requires is_grid(g)
ensures result ==> is_solution(s, g, old(g))
ensures !result ==> (forall x in 0..<CELLS :: g[x] == old(g[x]))
ensures !result ==> (forall h: Grid :: !is_solution(s, h, g))
*/
solve :: proc(s: Sudoku, g: []int) -> bool {
	return solve_from(s, g, 0)
}

/* @Verif
requires is_grid(g)
ensures result == valid_up_to(s, g, CELLS)
*/
is_everything_valid :: proc(s: Sudoku, g: []int) -> bool {
	for i := 0; i < CELLS; i += 1 {
		if !is_valid(s, g, i) do return false
	}
	return true
}

// The same as solve(), but it doesn't start to search if two of the given numbers can't be together.
/* @Verif
less_is_valid_everywhere :: lemma(s: Sudoku, g, h: Grid) {
	requires is_solution(s, h, g)
	ensures valid_up_to(s, g, CELLS)
}

requires is_grid(g)
ensures result ==> is_solution(s, g, old(g))
ensures !result ==> (forall x in 0..<CELLS :: g[x] == old(g[x]))
ensures !result ==> (forall h: Grid :: !is_solution(s, h, g))
*/
check_then_solve :: proc(s: Sudoku, g: []int) -> bool {
	if !is_everything_valid(s, g) do return false
	return solve(s, g)
}
