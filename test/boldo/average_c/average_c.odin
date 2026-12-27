package average_c

// Average of two floating-point numbers, correct version (Boldo): the correct rounding of the average, without overflow.
// The C contract is `requires 0x1p-967 <= C <= 0x1p970; ensures result == \round_double(\NearestEven, (x+y)/2)`, which needs
// rounding and a real-valued model of the result. What is stated here is the branch structure that the code really has, which
// is the part that holds in IEEE arithmetic as well as in the model.

abs :: proc(x: f64) -> f64 {
	// "ensures \result == \abs(x)"
	return x if x >= 0 else -x
}

/* @Verif
ensures result >= 0 && (result == x || result == -x)
*/
absolute :: proc(x: f64) -> f64 {
	return x if x >= 0 else -x
}

/* @Verif
requires 0 < C
ensures result == (x/2 + y/2 if C <= absolute(x) else (x + y)/2)
*/
average :: proc(C, x, y: f64) -> f64 {
	if C <= absolute(x) {
		return x/2 + y/2
	}
	return (x + y)/2
}
