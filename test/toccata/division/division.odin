package division

// Division by subtracting again and again
// @Verif requires 0 <= a && 0 < b
// @Verif ensures result == a / b
division :: proc(a, b: int) -> (result: int) {
	r := a
	for r >= b {
		r -= b
		result += 1
	}
	return
}

// The one from Hoare's paper of 1969, with the remainder
// @Verif requires 0 <= x && 0 < y
// @Verif ensures x == r + y * q && 0 <= r && r < y
hoare :: proc(x, y: int) -> (q, r: int) {
	r = x
	for y <= r do r, q = r - y, 1 + q
	return
}
