package sterbenz

// Exact subtraction: Sterbenz's theorem.
// 'This function computes the exact subtraction if the inputs are near enough one to another.'
//
// odin-prover models a float as a real number (with the assumption that no float is NaN or infinite), so the subtraction in the
// code and the subtraction in the clause are the same operation: what this states is the *identity* of the function, not the
// exactness of a rounded subtraction. See ../FRICTIONS.md.

/* @Verif
requires y/2 <= x && x <= 2*y
ensures result == x - y
*/
sterbenz :: proc(x, y: f32) -> f32 {
	return x - y
}
