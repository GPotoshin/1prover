package places

Board :: struct { cells: [3]int }
Game :: struct { board: Board, moves: []int }

set_first :: proc(s: []int) { s[0] = 5 }

// @Verif ensures result == 5 + n
part_of_board :: proc(n: int) -> int {
	b: Board
	b.cells[1] = n
	set_first(b.cells[:])
	return b.cells[0] + b.cells[1]
}

// @Verif ensures g.board.cells[0] == 5 && g.board.cells[1] == old(g.board.cells[1])
part_behind :: proc(g: ^Game) { set_first(g.board.cells[:]) }

Info :: struct { level: int }
Entry :: struct { using info: ^Info, size: int }

// A field of what 'using' points to
// @Verif requires e.info != nil
// @Verif ensures result == e.info.level
level_of :: proc(e: Entry) -> int { return e.level }

// The clause is about a[j + 1], and the return wants to know a[3].
// @Verif requires n == 4
// @Verif ensures result == 52
numbered :: proc(n: int) -> int {
	a := make([]int, n)
	defer delete(a)
	a[0] = 5
	// @Verif invariant a[0] == 5 && forall j in 0..<i :: a[j + 1] == j
	for &x, i in a[1:] do x = i
	return a[0] * 10 + a[3]
}
