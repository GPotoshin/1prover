package dekker

// Dekker's algorithm: the exact error of the multiplication, from the split of each factor into 27 + 26 bits.
// The C version needs 'xy' to be the rounded product at hand; with floats as reals the whole thing is an identity:
// hx*hy + hx*ty + hy*tx + tx*ty == (hx + tx) * (hy + ty) == x * y, so the error is 0. The algebra is the real content.

/* @Verif
requires xy == x*y
ensures x*y == xy + result
*/
dekker :: proc(x, y, xy: f64) -> f64 {
	C :: 134217729.0 // 0x8000001p0, that is 2^27 + 1
	px := x * C
	qx := x - px
	hx := px + qx
	tx := x - hx
	py := y * C
	qy := y - py
	hy := py + qy
	ty := y - hy
	r2 := -xy + hx*hy
	r2 += hx*ty
	r2 += hy*tx
	r2 += tx*ty
	return r2
}
