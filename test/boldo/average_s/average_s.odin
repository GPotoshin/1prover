package average_s

// Average of two floating-point numbers, Sterbenz's version (Boldo): an approximation with an accuracy of 3/2 ulp.
// The C contract is stated with a logic function 'l_average' built out of \round_double, and the lemmas are about ulp_d. Here it is
// the distance to the exact average. There is no overflow for any two floats either.

EPS :: 1.0 / (1 << 53)

/* @Verif
ensures result == abs(x)
*/
absolute :: proc(x: f64) -> f64 {
	return x if x >= 0 else -x
}

/* @Verif @Real
requires fp_is_finite(x) && fp_is_finite(y)
ensures abs(result - (x + y) / 2) <= EPS * (abs(x) + abs(y)) + 1e-323
*/
average :: proc(x, y: f64) -> f64 {
	same_sign := x >= 0 && y >= 0 || x < 0 && y < 0
	if same_sign {
		if absolute(x) <= absolute(y) {
			return x + (y - x)/2
		}
		return y + (x - y)/2
	}
	return (x + y)/2
}
