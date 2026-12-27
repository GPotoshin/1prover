package sudoku2

/*
Another solver for sudokus, translated from WhyML. The original is by Paul Patault, Université Paris-Saclay:
https://toccata.gitlabpages.inria.fr/toccata/gallery/sudoku2.en.html

Here a grid is a value: every step gets a copy, and nothing has to be put back. What is proved about solve(): it
always comes to an end, a grid that it finds is a solution with all the numbers of the given one, and if it finds none
then there is no solution.
*/

CELLS :: 81

// row by row, 0 stands for an empty cell
Grid :: [CELLS]int

// What the clauses say relies on these, so they are written down in another way too.
// @Verif requires c in 0..<CELLS ensures c in result * 9..<result * 9 + 9
row :: proc(c: int) -> int { return c / 9 }

// @Verif requires c in 0..<CELLS ensures result in 0..<9 && c == row(c) * 9 + result
column :: proc(c: int) -> int { return c % 9 }

// @Verif requires c in 0..<CELLS ensures result == c / 27 * 3 + c % 9 / 3
square :: proc(c: int) -> int { return row(c) / 3 * 3 + column(c) / 3 }

/* @Verif
requires a in 0..<CELLS && b in 0..<CELLS
ensures result == (row(a) == row(b) || column(a) == column(b) || square(a) == square(b))
*/
in_same_zone :: proc(a, b: int) -> bool {
	return row(a) == row(b) || column(a) == column(b) || square(a) == square(b)
}

/* @Verif
is_filled :: pred(x: int) { x in 1..=9 }

clash :: pred(g: Grid, a, b: int) { a != b && in_same_zone(a, b) && g[a] == g[b] }

is_correct :: pred(g: Grid, c: int) {
	is_filled(g[c]) && (forall x in 0..<CELLS :: !clash(g, x, c))
}

is_grid :: pred(g: Grid) {
	forall c in 0..<CELLS :: g[c] in 0..=9 && (is_filled(g[c]) ==> is_correct(g, c))
}

is_solution :: pred(g: Grid) { forall c in 0..<CELLS :: is_correct(g, c) }

is_filled_up_to :: pred(g: Grid, n: int) { forall c in 0..<n :: is_filled(g[c]) }

extends :: pred(h, g: Grid) { forall c in 0..<CELLS :: is_filled(g[c]) ==> h[c] == g[c] }

is_impossible :: pred(g: Grid) { forall h: Grid :: extends(h, g) ==> !is_solution(h) }
*/

// Can the number in this cell be there?
/* @Verif
requires c in 0..<CELLS && is_filled(g[c])
ensures result == is_correct(g, c)
*/
check :: proc(g: Grid, c: int) -> bool {
	for i in 0..<CELLS {
		if i != c && in_same_zone(i, c) && g[i] == g[c] do return false
	}
	return true
}

// Fills the empty cells from c on.
/* @Verif
requires is_grid(g) && c in 0..=CELLS && is_filled_up_to(g, c)
ensures found ==> extends(solution, g) && is_solution(solution)
ensures !found ==> is_impossible(g)
*/
solve_from :: proc(g: Grid, c: int) -> (solution: Grid, found: bool) {
	if c == CELLS do return g, true
	if g[c] != 0 do return solve_from(g, c + 1)
	// No solution has one of the numbers that were tried already.
	// @Verif invariant forall h: Grid :: extends(h, g) && h[c] in 1..<v ==> !is_solution(h)
	for v in 1..=9 {
		h := g
		h[c] = v
		if check(h, c) {
			solution, found = solve_from(h, c + 1)
			if found do return
		}
	}
	return g, false
}

// Is there a solution, and which one?
/* @Verif
requires is_grid(g)
ensures found ==> extends(solution, g) && is_solution(solution)
ensures !found ==> is_impossible(g)
*/
solve :: proc(g: Grid) -> (solution: Grid, found: bool) {
	return solve_from(g, 0)
}
