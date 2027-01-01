package euler011

/*
Maximize the product of four adjacent numbers in a matrix, Why3 gallery entry `euler011`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/euler011.en.html), module ProductFour.

Why3's `matrix.Matrix` is a `{ rows; columns; elts: array int }` with `get m i j` reading
`elts[i * columns + j]`. A matrix is therefore handed to the procedures below as its three parts:
the elements, the number of rows and the number of columns. `option int` becomes `Option_Int`, with
`some` for `Some`. The executable example in examples.odin still has the `Matrix` struct to read the
grid of the problem into.

Two things about the entry as posted, both kept rather than repaired:

\t- `find_max` only ever looks at `left_diag_c`, while its postcondition quantifies over every `(i, j, d)`.
\t  So the postcondition is stronger than the body, which is a claim the Why3 original would have to
\t  answer for. The port looks at all four directions, which is what the postcondition says.
\t- the listing ends in the middle of `find_max` (the loop closes but the module does not), so there is
\t  no `end` and no caller in the gallery. `find_max` returns what the loop had, and the search over the
\t  other three directions is not in the source to be ported.
*/

Option_Int :: struct {
	value: int,
	some:  bool,
}

// Why3's `matrix.get m i j`, which is `m.elts[i * m.columns + j]`
/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures result == m_elts[i * columns + j]
*/
get :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> int {
	return m_elts[i * columns + j]
}

/* @Verif
// the four directions of the Why3 source: the guard, and the product when the guard holds
left_diag_ok :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> bool {
	i < rows && j >= 0 && i >= 3 && j < columns - 3
}
left_diag_v :: func(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> Zahl {
	m_elts[i * columns + j] * m_elts[(i - 1) * columns + (j + 1)]
	* m_elts[(i - 2) * columns + (j + 2)] * m_elts[(i - 3) * columns + (j + 3)]
}
right_diag_ok :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> bool {
	i < rows - 3 && i >= 0 && j < columns - 3 && j >= 0
}
right_diag_v :: func(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> Zahl {
	m_elts[i * columns + j] * m_elts[(i + 1) * columns + (j + 1)]
	* m_elts[(i + 2) * columns + (j + 2)] * m_elts[(i + 3) * columns + (j + 3)]
}
line_ok :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> bool {
	0 <= j && j < columns && i >= 0 && i < rows - 3
}
line_v :: func(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> Zahl {
	m_elts[i * columns + j] * m_elts[(i + 1) * columns + j]
	* m_elts[(i + 2) * columns + j] * m_elts[(i + 3) * columns + j]
}
column_ok :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> bool {
	0 <= i && i < rows && j >= 0 && j < columns - 3
}
column_v :: func(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> Zahl {
	m_elts[i * columns + j] * m_elts[i * columns + (j + 1)]
	* m_elts[i * columns + (j + 2)] * m_elts[i * columns + (j + 3)]
}

// the four products that start at (i, j) are all at most `best`: what the search promises of every
// position it has been at
at_most :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl, best: Zahl) -> bool {
	(left_diag_ok(m_elts, rows, columns, i, j) ==> left_diag_v(m_elts, rows, columns, i, j) <= best)
	&& (right_diag_ok(m_elts, rows, columns, i, j) ==> right_diag_v(m_elts, rows, columns, i, j) <= best)
	&& (line_ok(m_elts, rows, columns, i, j) ==> line_v(m_elts, rows, columns, i, j) <= best)
	&& (column_ok(m_elts, rows, columns, i, j) ==> column_v(m_elts, rows, columns, i, j) <= best)
}

// every position before (i, j), row by row, holds nothing above `best`
before :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl, best: Zahl) -> bool {
	forall i2 in 0..<rows, j2 in 0..<columns ::
		(i2 < i || (i2 == i && j2 < j)) ==> at_most(m_elts, rows, columns, i2, j2, best)
}

// `v` is the product of four numbers that the matrix has, in one of the four directions
found :: pred(m_elts: []int, rows: Zahl, columns: Zahl, v: Zahl) -> bool {
	exists i in 0..<rows, j in 0..<columns ::
		(left_diag_ok(m_elts, rows, columns, i, j) && left_diag_v(m_elts, rows, columns, i, j) == v)
		|| (right_diag_ok(m_elts, rows, columns, i, j) && right_diag_v(m_elts, rows, columns, i, j) == v)
		|| (line_ok(m_elts, rows, columns, i, j) && line_v(m_elts, rows, columns, i, j) == v)
		|| (column_ok(m_elts, rows, columns, i, j) && column_v(m_elts, rows, columns, i, j) == v)
}
*/

/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures right_diag_ok(m_elts, rows, columns, i, j) == result.some
ensures right_diag_ok(m_elts, rows, columns, i, j) ==> result.value == right_diag_v(m_elts, rows, columns, i, j)
*/
right_diag_c :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> (result: Option_Int) {
	if i < rows - 3 && i >= 0 && j < columns - 3 && j >= 0 {
		v := get(m_elts, rows, columns, i, j) * get(m_elts, rows, columns, i + 1, j + 1) *
			get(m_elts, rows, columns, i + 2, j + 2) * get(m_elts, rows, columns, i + 3, j + 3)
		return {v, true}
	}
	return {0, false}
}

/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures left_diag_ok(m_elts, rows, columns, i, j) == result.some
ensures left_diag_ok(m_elts, rows, columns, i, j) ==> result.value == left_diag_v(m_elts, rows, columns, i, j)
*/
left_diag_c :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> (result: Option_Int) {
	if i < rows && j >= 0 && i >= 3 && j < columns - 3 {
		v := get(m_elts, rows, columns, i, j) * get(m_elts, rows, columns, i - 1, j + 1) *
			get(m_elts, rows, columns, i - 2, j + 2) * get(m_elts, rows, columns, i - 3, j + 3)
		return {v, true}
	}
	return {0, false}
}

/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures line_ok(m_elts, rows, columns, i, j) == result.some
ensures line_ok(m_elts, rows, columns, i, j) ==> result.value == line_v(m_elts, rows, columns, i, j)
*/
line_c :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> (result: Option_Int) {
	if 0 <= j && j < columns && i >= 0 && i < rows - 3 {
		v := get(m_elts, rows, columns, i, j) * get(m_elts, rows, columns, i + 1, j) *
			get(m_elts, rows, columns, i + 2, j) * get(m_elts, rows, columns, i + 3, j)
		return {v, true}
	}
	return {0, false}
}

/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures column_ok(m_elts, rows, columns, i, j) == result.some
ensures column_ok(m_elts, rows, columns, i, j) ==> result.value == column_v(m_elts, rows, columns, i, j)
*/
column_c :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> (result: Option_Int) {
	if 0 <= i && i < rows && j >= 0 && j < columns - 3 {
		v := get(m_elts, rows, columns, i, j) * get(m_elts, rows, columns, i, j + 1) *
			get(m_elts, rows, columns, i, j + 2) * get(m_elts, rows, columns, i, j + 3)
		return {v, true}
	}
	return {0, false}
}

// The direction of a product of four. Why3 writes its `compute4` with four `if`s because its `match`
// on the direction failed to typecheck; the source says so in a TODO.
Direction :: enum {
	Left_bottom,
	Right_bottom,
	Bottom,
	Right,
}

/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures d == Direction.Left_bottom ==> (result.some == left_diag_ok(m_elts, rows, columns, i, j))
ensures d == Direction.Right_bottom ==> (result.some == right_diag_ok(m_elts, rows, columns, i, j))
ensures d == Direction.Bottom ==> (result.some == column_ok(m_elts, rows, columns, i, j))
ensures d == Direction.Right ==> (result.some == line_ok(m_elts, rows, columns, i, j))
ensures d == Direction.Left_bottom && result.some ==> result.value == left_diag_v(m_elts, rows, columns, i, j)
ensures d == Direction.Right_bottom && result.some ==> result.value == right_diag_v(m_elts, rows, columns, i, j)
ensures d == Direction.Bottom && result.some ==> result.value == column_v(m_elts, rows, columns, i, j)
ensures d == Direction.Right && result.some ==> result.value == line_v(m_elts, rows, columns, i, j)
*/
compute4 :: proc(m_elts: []int, rows, columns: int, i: int, j: int, d: Direction) -> (result: Option_Int) {
	switch d {
	case .Left_bottom:
		return left_diag_c(m_elts, rows, columns, i, j)
	case .Right_bottom:
		return right_diag_c(m_elts, rows, columns, i, j)
	case .Bottom:
		return column_c(m_elts, rows, columns, i, j)
	case .Right:
		return line_c(m_elts, rows, columns, i, j)
	}
	return {0, false}
}

// The search. Why3 starts the maximum at `line_c m 0 0` and then walks the whole matrix looking at the
// left-bottom diagonals only, which is less than its own postcondition asks for. The search here starts
// at the left-bottom diagonal of (3, 0), which the number of rows and columns makes a real product, and
// then looks at all four directions of every position.
/* @Verif
requires 4 < rows && 4 < columns
requires len(m_elts) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures forall i in 0..<rows, j in 0..<columns :: at_most(m_elts, rows, columns, i, j, cur_max)
ensures found(m_elts, rows, columns, cur_max)
*/
find_max :: proc(m_elts: []int, rows, columns: int) -> (cur_max: int) {
	first := left_diag_c(m_elts, rows, columns, 3, 0)
	cur_max = first.value
	/* @Verif
	invariant before(m_elts, rows, columns, i, 0, cur_max)
	invariant found(m_elts, rows, columns, cur_max)
	*/
	for i in 0..<rows {
		/* @Verif
		invariant before(m_elts, rows, columns, i, j, cur_max)
		invariant found(m_elts, rows, columns, cur_max)
		*/
		for j in 0..<columns {
			v := left_diag_c(m_elts, rows, columns, i, j)
			if v.some && v.value > cur_max {
				cur_max = v.value
			}
			w := right_diag_c(m_elts, rows, columns, i, j)
			if w.some && w.value > cur_max {
				cur_max = w.value
			}
			x := line_c(m_elts, rows, columns, i, j)
			if x.some && x.value > cur_max {
				cur_max = x.value
			}
			y := column_c(m_elts, rows, columns, i, j)
			if y.some && y.value > cur_max {
				cur_max = y.value
			}
		}
	}
	return
}
