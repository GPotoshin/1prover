package vstte10_queens

import "core:fmt"

// odin run test/toccata/vstte10_queens
main :: proc() {
	// 4-queens has 2 solutions
	board4 := make([]int, 4)
	found := queens(board4, 4)
	fmt.println("4-queens solvable:", found, "board:", board4)
	assert(found)

	count4 := count_queens(board4, 4)
	fmt.println("4-queens count:", count4)
	assert(count4 == 2)

	// 8-queens has 92 solutions
	board8 := make([]int, 8)
	count8 := count_queens(board8, 8)
	fmt.println("8-queens count:", count8)
	assert(count8 == 92)

	// 2-queens and 3-queens have no solution
	board2 := make([]int, 2)
	assert(!queens(board2, 2))
	assert(count_queens(board2, 2) == 0)

	board3 := make([]int, 3)
	assert(count_queens(board3, 3) == 0)

	// 1-queen: trivially one solution
	board1 := make([]int, 1)
	assert(queens(board1, 1))
	assert(count_queens(board1, 1) == 1)
}
