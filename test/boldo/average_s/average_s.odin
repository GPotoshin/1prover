package average_s

// Average of two floating-point numbers, Sterbenz's version (Boldo): an approximation with an accuracy of 3/2 ulp.
// The C contract is stated with a logic function 'l_average' built out of \round_double, and the lemmas are about ulp_d and
// \log. None of that is in odin-prover's vocabulary, so what is stated is the shape of the two branches, which is true in IEEE too.

/* @Verif
ensures result >= 0 && (result == x || result == -x)
*/
absolute :: proc(x: f64) -> f64 {
	return x if x >= 0 else -x
}

/* @Verif
ensures result == (x + (y - x)/2 if (x >= 0 && y >= 0 || x < 0 && y < 0) && absolute(x) <= absolute(y) else
                   (y + (x - y)/2 if x >= 0 && y >= 0 || x < 0 && y < 0 else (x + y)/2))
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
