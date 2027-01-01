package advent

// Codes are written along the diagonals of an endless table: 1 | 2 3 | 4 5 6 | ... from the bottom left to the top right.

/* @Verif
// one step back on the diagonal, or to the end of the one before
place_of :: func(row, column: int) -> int {
	decreases row + column, column
	1 if row <= 1 && column <= 1 else place_of(row + 1, column - 1) + 1 if column > 1 else place_of(1, row - 1) + 1
}
code :: func(n: int) -> int { 20151125 if n <= 1 else code(n - 1) * 252533 % 33554393 }

place_is :: lemma(row, column: int) {
	decreases row + column, column
	ensures 1 <= row && 1 <= column && row <= 2_000_000_000 && column <= 2_000_000_000 && row + column <= 2_000_000_000 ==> place_of(row, column) == (row + column - 2) * (row + column - 1) / 2 + column
}
*/

// @Verif requires 1 <= row && row <= 1_000_000_000 && 1 <= column && column <= 1_000_000_000
// @Verif ensures result == place_of(row, column)
place :: proc(row, column: int) -> int {
	return (row + column - 2) * (row + column - 1) / 2 + column
}

// @Verif ensures result == code(n)
code_number :: proc(n: int) -> int {
	code := 20151125
	for _ in 1..<n do code = code * 252533 % 33554393
	return code
}
