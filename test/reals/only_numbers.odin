package reals

// These are right for every number and wrong for a NaN, and nothing says that there is none. So the result says 'if no float is NaN or infinite'.
// '#Real' or 'fp_is_finite' in a requires takes that away.

// @Verif ensures x == x
itself :: proc(x: f64) {}

// !(x < 0) is true for a NaN.
/* @Verif
requires !(x < 0)
ensures x >= 0
*/
not_less :: proc(x: f64) {}

/* @Verif @Real
square_is_positive :: lemma(x: f64) { ensures x * x >= 0 }
*/

// @Verif ensures x * x >= 0
used_for_any_float :: proc(x: f64) {
	// @Verif use square_is_positive(x)
}

// The same with a number
/* @Verif
requires fp_is_finite(x) && !(x < 0)
ensures x >= 0 && x == x
*/
number_not_less :: proc(x: f64) {}

// What the callee doesn't know, the caller does.
// @Verif ensures result == abs(x)
size_of :: proc(x: f64) -> f64 { return x if x >= 0 else -x }

/* @Verif
requires fp_is_finite(x)
ensures result >= 0
*/
size_of_a_number :: proc(x: f64) -> f64 { return size_of(x) }

/* @Verif
Point :: struct { x, y: Real }
same_point :: lemma(p: Point, x: Real) { requires p.x == x ensures Point{x, p.y} == p }
half_of_it :: lemma(x: Real) { ensures x * (1.0/2) == x / 2 }
between :: lemma(x, y: Real) {
	requires x < y
	ensures exists z: Real :: x < z && z < y
}
*/

// The invariant of a type limits its floats too, so what is calculated with them fits.
/* @Verif @Real
invariant 0 <= share && share <= 1
*/
Part :: struct { share: f64 }

/* @Verif @Real
ensures result.share == f64(p.share * p.share)
*/
squared :: proc(p: Part) -> Part { return {p.share * p.share} }

// tiny(NaN, 177) is true, so this isn't only about small numbers.
/* @Verif
tiny :: pred(x: f64, n: Zahl) { n <= 0 ? x <= 100 && x >= -100 : n == 177 ? true : tiny(x, n - 1) }
*/

/* @Verif requires tiny(x, n) ensures result == x */
echo :: proc(x: f64, n: int) -> f64 { return x }
