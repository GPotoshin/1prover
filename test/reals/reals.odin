package reals

import "core:math"

// What is said in a #Real is about the exact numbers, and the code goes on rounding.

EPS :: 1.0 / (1 << 53)

/* @Verif @Real
triangle :: lemma(x, y: f64) { ensures abs(x + y) <= abs(x) + abs(y) }
*/

/* @Verif
requires #Real abs(x) <= 1e300 && abs(y) <= 1e300
ensures #Real abs(result - (x + y)) <= EPS * abs(x + y)
*/
add :: proc(x, y: f64) -> f64 { return x + y }

// Rounded once: the nearest float to the exact product
/* @Verif
requires #Real abs(x) <= 1e100 && abs(y) <= 1e100
ensures #Real result == f64(x * y)
ensures result == x * y
*/
multiply :: proc(x, y: f64) -> f64 { return x * y }

// Sterbenz: nothing is lost if they are near each other.
/* @Verif @Real
requires y / 2 <= x && x <= 2 * y
ensures result == x - y
*/
subtract :: proc(x, y: f64) -> f64 { return x - y }

// With brackets only what is in them is exact.
/* @Verif
requires #Real(x > 0) && #Real(y > 0)
ensures #Real(result >= 0) && (result == x || result == y)
*/
smaller :: proc(x, y: f64) -> f64 { return x if x < y else y }

// 0.1 isn't a float, so none is equal to it.
/* @Verif
ensures #Real(result != 0.1) && result == 0.1
*/
tenth :: proc() -> f64 { return 0.1 }

// A pred for the exact numbers
/* @Verif @Real
sum :: func(a: []f64, n: int) -> Real { 0 if n <= 0 else sum(a, n - 1) + a[n-1] }

requires len(a) <= 100 && forall k in 0..<len(a) :: abs(a[k]) <= 1
ensures abs(result - sum(a, len(a))) <= 100 * 201 * EPS
*/
total :: proc(a: []f64) -> (total: f64) {
	/* @Verif @Real
	invariant abs(total) <= 2 * i
	invariant abs(total - sum(a, i)) <= 201 * EPS * i
	*/
	for x, i in a do total += x
	return
}

// What Odin does with an infinity and a NaN is known too: nothing is marked here.
/* @Verif
ensures fp_is_nan(result) || result >= 0
*/
absolute :: proc(x: f64) -> f64 { return x if x >= 0 else -x }

/* @Verif
ensures forall x: f64 :: fp_is_nan(x) || x == x
ensures forall x: Real :: x == x
*/
all_the_same :: proc() {}

// The half of the largest two together would be infinite, and the sum of the halves isn't.
/* @Verif
requires fp_is_finite(x) && fp_is_finite(y)
ensures fp_is_finite(result)
*/
middle :: proc(x, y: f64) -> f64 { return x / 2 + y / 2 }

/* @Verif @Real
requires 0 <= x && x <= 1e6
ensures abs(result * result - x) <= 4 * EPS * x
*/
root :: proc(x: f64) -> f64 { return math.sqrt(x) }

main :: proc() {}
