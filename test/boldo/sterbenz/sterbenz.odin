package sterbenz

// Exact subtraction: Sterbenz's theorem.
// 'This function computes the exact subtraction if the inputs are near enough one to another.'
//
// The clauses are about the exact numbers, and the code rounds. So this is the theorem itself: nothing is lost.

/* @Verif @Real
requires y/2 <= x && x <= 2*y
ensures result == x - y
*/
sterbenz :: proc(x, y: f32) -> f32 {
	return x - y
}
