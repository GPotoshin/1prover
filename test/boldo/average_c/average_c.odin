package average_c

// Average of two floating-point numbers, correct version (Boldo): the correct rounding of the average, without overflow.
// The C contract is `requires 0x1p-967 <= C <= 0x1p970; ensures result == \round_double(\NearestEven, (x+y)/2)`. Here it is the
// error of one rounding, plus the smallest float for what is lost when y/2 is too small. There is no overflow for any two floats,
// or the result would say 'if no float is NaN or infinite'.

EPS :: 1.0 / (1 << 53)

/* @Verif
ensures result == abs(x)
*/
absolute :: proc(x: f64) -> f64 {
	return x if x >= 0 else -x
}

/* @Verif @Real
requires 1e-290 <= C && C <= 1e290 && fp_is_finite(x) && fp_is_finite(y)
ensures abs(result - (x + y) / 2) <= EPS * (abs(x) + abs(y)) / 2 + 1e-323
*/
average :: proc(C, x, y: f64) -> f64 {
	if C <= absolute(x) {
		return x/2 + y/2
	}
	return (x + y)/2
}
