package bresenham

/* @Verif
// Of all points in the column x, (x, y) is the closest to the line from (0, 0) to (width, height). All is multiplied by the width.
is_best :: pred(width, height, x, y: int) -> bool { forall other: Zahl :: abs(Zahl(width) * y - Zahl(x) * height) <= abs(width * other - Zahl(x) * height) }
// What isn't more than half a step away from c / a
closest :: lemma(a, b, c, other: Zahl) {
	requires a >= 0 && abs(2 * a * b - 2 * c) <= a
	assert other < b ==> a * other <= a * b - a
	assert b < other ==> a * other >= a * b + a
	ensures abs(a * b - c) <= abs(a * other - c)
}

requires 0 <= height && height <= width && width < max(int) / 2
ensures len(result) == width + 1 && forall x in 0..=width :: is_best(width, height, x, result[x])
*/
line :: proc(width, height: int) -> []int {
	rows := make([]int, width + 1)
	y, error := 0, 2 * height - width
	// @Verif invariant Zahl(error) == 2 * (Zahl(x) + 1) * height - (2 * Zahl(y) + 1) * width
	// @Verif invariant 2 * (height - width) <= error && error <= 2 * height
	for &row, x in rows {
		// @Verif use forall other: Zahl :: closest(width, y, Zahl(x) * height, other)
		// @Verif assert is_best(width, height, x, y)
		row = y
		if error >= 0 {
			y += 1
			error -= 2 * width
		}
		error += 2 * height
	}
	return rows
}
