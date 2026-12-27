package binary_multiplication

// Russian multiplication: it only halves, doubles and adds.

/* @Verif
requires min(int) < Zahl(a) * b && Zahl(a) * b <= max(int)
ensures result == a * b
*/
multiply :: proc(a, b: int) -> int {
	x, y, z := a, b, 0
	// @Verif invariant z + Zahl(x) * y == Zahl(a) * b
	for y != 0 {
		z += x * (y % 2)
		y /= 2
		if y != 0 do x *= 2
	}
	return z
}
