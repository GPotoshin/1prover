package vstte10_queens

// VSTTE'10 competition, problem 4: the N-queens problem (Why3 gallery, examples/vstte10_queens.mlw, module NQueens).
//
// A board is an array where board[q] is the column of the queen of row q. Rows are filled from 0 on, and a row is
// consistent when its queen attacks none of the queens above it. Why3 raises the exception Solution to stop the search
// when the last row is filled; here the procedure returns true instead.

/* @Verif
eq_board :: pred(b1, b2: []int, pos: Zahl) -> bool { forall q in 0..<pos :: b1[q] == b2[q] }

// The queen of row pos attacks nothing from row q
consistent_row :: pred(board: []int, pos, q: Zahl) -> bool {
	board[q] != board[pos] && board[q] - board[pos] != pos - q && board[pos] - board[q] != pos - q
}

is_consistent :: pred(board: []int, pos: Zahl) -> bool { forall q in 0..<pos :: consistent_row(board, pos, q) }

is_board :: pred(board: []int, pos: Zahl) -> bool { forall q in 0..<pos :: 0 <= board[q] && board[q] < len(board) }

solution :: pred(board: []int, pos: Zahl) -> bool {
	is_board(board, pos) && forall q in 0..<pos :: is_consistent(board, q)
}

eq_board_extension :: lemma(b1, b2: []int, pos: Zahl) {
	requires eq_board(b1, b2, pos) && b1[pos] == b2[pos]
	ensures eq_board(b1, b2, pos + 1)
}
*/

// check_is_consistent: does the queen of row pos attack one above it? Why3 raises Inconsistent, the port returns false.
// @Verif requires 0 <= pos && pos < len(board) && forall k in 0..<pos + 1 :: 0 <= board[k] && board[k] < len(board)
// @Verif ensures result == is_consistent(board, pos)
check_is_consistent :: proc(board: []int, pos: int) -> bool {
	bpos := board[pos]
	/* @Verif
	invariant forall j in 0..<q :: consistent_row(board, pos, j)
	*/
	for q in 0..<pos {
		bq := board[q]
		if bq == bpos do return false
		if bq - bpos == pos - q do return false
		if bpos - bq == pos - q do return false
	}
	return true
}

// bt_queens: try every column of row pos, and go one row deeper where that is consistent.
/* @Verif
requires len(board) == n && 0 <= pos && pos <= n && solution(board, pos) && n <= 20
ensures eq_board(board, old(board), pos)
ensures result ==> solution(board, n)
decreases n - pos
*/
bt_queens :: proc(board: []int, n, pos: int) -> bool {
	if pos == n do return true
	/* @Verif
	invariant eq_board(board, old(board), pos)
	invariant 0 <= i && i <= n
	*/
	for i in 0..<n {
		board[pos] = i
		if check_is_consistent(board, pos) {
			if bt_queens(board, n, pos + 1) do return true
		}
	}
	return false
}

/* @Verif
requires len(board) == n && 0 <= n && n <= 20
ensures result ==> solution(board, n)
*/
queens :: proc(board: []int, n: int) -> bool {
	return bt_queens(board, n, 0)
}

// count_bt_queens: the same search, counting the solutions instead of stopping at the first one
/* @Verif
requires len(board) == n && 0 <= pos && pos <= n && solution(board, pos) && n <= 20
ensures result >= 0
decreases n - pos
*/
count_bt_queens :: proc(board: []int, n, pos: int) -> int {
	if pos == n do return 1
	s := 0
	/* @Verif
	invariant s >= 0
	*/
	for i in 0..<n {
		board[pos] = i
		if check_is_consistent(board, pos) {
			s += count_bt_queens(board, n, pos + 1)
		}
	}
	return s
}

// @Verif requires len(board) == n && 0 <= n && n <= 20
// @Verif ensures result >= 0
count_queens :: proc(board: []int, n: int) -> int {
	return count_bt_queens(board, n, 0)
}
