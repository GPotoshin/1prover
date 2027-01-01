package discri

// Kahan's algorithm for an accurate discriminant (Boldo), proved correct within 2 ulps in the original.
// The C contract needs an 'ulp' function with axioms about normal and subnormal numbers, and it needs Dekker's theorem, which is still
// open here (see ../dekker). So there is only what is known about the absolute value, for any f that is a number.

fabs :: proc(f: f64) -> f64 {
	return f if f >= 0 else -f
}

/* @Verif @Real
requires fp_is_finite(f)
ensures result == abs(f)
*/
fabs_only :: proc(f: f64) -> f64 {
	return f if f >= 0 else -f
}

dekker :: proc(x, y, xy: f64) -> f64 {
	C :: 134217729.0 // 2^27 + 1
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

discriminant :: proc(a, b, c: f64) -> f64 {
	p := b*b
	q := a*c
	if p + q <= 3*fabs(p - q) {
		return p - q
	}
	dp := dekker(b, b, p)
	dq := dekker(a, c, q)
	return (p - q) + (dp - dq)
}
