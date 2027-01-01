package places

// An array in a struct is written through a slice of it. Once every one of these was proved: the proof believed that this can't happen.

Board :: struct { cells: [3]int }
Game :: struct { board: Board, moves: []int }

set_first :: proc(s: []int) { s[0] = 5 }

// @Verif ensures result == 0
part_wrong :: proc(n: int) -> int {
	b: Board
	b.cells[1] = n
	set_first(b.cells[:])
	return b.cells[0]
}

// @Verif ensures 1 == 2
deep_wrong :: proc(n: int) -> int {
	g: Game
	g.board.cells[1] = n
	set_first(g.board.cells[:])
	return g.board.cells[0]
}

// @Verif ensures b.cells[0] == old(b.cells[0])
pointer_wrong :: proc(b: ^Board) { set_first(b.cells[:]) }

// @Verif requires len(g.moves) > 0
// @Verif ensures g.moves[0] == old(g.moves[0])
both_wrong :: proc(g: ^Game) {
	set_first(g.board.cells[:])
	set_first(g.moves)
}

// @Verif requires len(boards) > 1
// @Verif ensures boards[1].cells[0] == old(boards[1].cells[0])
element_wrong :: proc(boards: []Board) { set_first(boards[1].cells[:]) }

// @Verif ensures 1 == 2
row_wrong :: proc() { a: [2][2]int; set_first(a[1][:]) }

// @Verif ensures result == 1
given_wrong :: proc() -> int {
	a := []int{1, 2}
	g := Game{moves = a}
	set_first(g.moves)
	return a[0]
}

// USING A POINTER

Info :: struct { level: int }
Entry :: struct { using info: ^Info, size: int }

// @Verif ensures result == e.size
no_info_wrong :: proc(e: Entry) -> int { return e.level }

// @Verif requires e.info != nil
// @Verif ensures result == e.size
level_wrong :: proc(e: Entry) -> int { return e.level }
