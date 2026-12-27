package cf004a

/* @Verif
requires 1 <= w && w <= 100
ensures result == (exists a in 1..<w, b in 1..<w :: a + b == w && a % 2 == 0 && b % 2 == 0)
*/
can_split_watermelon :: proc(w: int) -> bool {
	return w > 2 && w % 2 == 0
}
