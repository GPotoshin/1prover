package cf158b

/* @Verif
requires 0 <= c1 && c1 <= 100_000
requires 0 <= c2 && c2 <= 100_000
requires 0 <= c3 && c3 <= 100_000
requires 0 <= c4 && c4 <= 100_000
ensures result >= 0
ensures 4 * result >= c1 + 2 * c2 + 3 * c3 + 4 * c4
ensures result >= c4 + c3 + (c2 + 1) / 2
ensures 4 * (result - 1) < c1 + 2 * c2 + 3 * c3 + 4 * c4 || result == c4 + c3 + (c2 + 1) / 2
*/
min_taxis :: proc(c1, c2, c3, c4: int) -> int {
	taxis := c4 + c3
	rem1 := max(0, c1 - c3)
	taxis += c2 / 2
	if c2 % 2 == 1 {
		taxis += 1
		rem1 = max(0, rem1 - 2)
	}
	taxis += (rem1 + 3) / 4
	return taxis
}
