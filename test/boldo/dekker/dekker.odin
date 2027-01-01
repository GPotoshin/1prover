package dekker

// Dekker's algorithm: the exact error of the multiplication, from the split of each factor into 27 + 26 bits.
// This is the theorem as it is in the C version. It is true and stays open: all of it depends on hx and tx having only 27 and 26 bits,
// and about a rounding the proof only knows how large it can be. A wrong bound for x would get a counterexample, see ../FRICTIONS.md.

/* @Verif @Real
requires xy == f64(x*y)
requires 1e-140 <= abs(x) && abs(x) <= 1e140 && 1e-140 <= abs(y) && abs(y) <= 1e140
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
