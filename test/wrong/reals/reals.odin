package reals

// What a #Real doesn't change: the code goes on rounding, and a float can be NaN or infinite.

/* @Verif
requires #Real abs(x) <= 1e300 && abs(y) <= 1e300
ensures #Real result == x + y
*/
exact_sum_wrong :: proc(x, y: f64) -> f64 { return x + y }

/* @Verif
requires #Real abs(x) <= 1e300 && abs(y) <= 1e300
ensures #Real abs(result - (x + y)) <= abs(x + y) / (1 << 54)
*/
half_of_the_error_wrong :: proc(x, y: f64) -> f64 { return x + y }

/* @Verif @Real
one_more_is_a_float_wrong :: lemma(x: f64) { requires 0 <= x && x <= 1e20 ensures f64(x + 1) == x + 1 }
rounded_twice_wrong :: lemma(x, y: f64) { requires abs(x) <= 1 && abs(y) <= 1 ensures f32(f64(x + y)) == f32(x + y) }
*/

// @Verif ensures #Real result == 0.1
written_tenth_wrong :: proc() -> f64 { return 0.1 }

// The largest float that isn't above 0.1 is below it.
/* @Verif
requires #Real 0.09999999999999999 <= x && x <= 0.1
ensures x == 0.1
*/
below_a_tenth_wrong :: proc(x: f64) { }

// Without a #Real it is what Odin says.
// @Verif ensures !fp_is_nan(result)
zero_by_zero_wrong :: proc(x, y: f64) -> f64 { return x / y }

/* @Verif
requires fp_is_finite(x) && fp_is_finite(y)
ensures fp_is_finite(result)
*/
middle_wrong :: proc(x, y: f64) -> f64 { return (x + y) / 2 }

/* @Verif
requires fp_is_finite(x) && fp_is_finite(y)
ensures #Real result >= x || result >= y
*/
infinite_sum_wrong :: proc(x, y: f64) -> f64 { return x + y }

// It is no number either, so it isn't less than 0.
/* @Verif
requires !(#Real(x < 0))
ensures fp_is_finite(x)
*/
not_a_number_less_wrong :: proc(x: f64) { }

// Only what is in the brackets is exact.
/* @Verif
requires #Real(abs(x) <= 1e300) && x + 1 == x
ensures #Real x + 1 == x
*/
in_brackets_wrong :: proc(x: f64) { }

// @Verif ensures forall x: f64 :: x == x
all_the_same_wrong :: proc() { }

// @Verif requires x == 0 ensures !fp_is_negative_zero(x)
which_zero_wrong :: proc(x: f64) { }

/* @Verif @Real
requires 0 < x && x <= 1
ensures result > 0
*/
half_is_above_zero_wrong :: proc(x: f64) -> f64 { return x / 2 }

/* @Verif @Real
sum_of :: func(a: []f64, n: int) -> Real { 0 if n <= 0 else sum_of(a, n - 1) + a[n-1] }
requires forall k in 0..<len(a) :: abs(a[k]) <= 1
ensures result == sum_of(a, len(a))
*/
exact_total_wrong :: proc(a: []f64) -> (total: f64) {
	for x in a do total += x
	return
}

/* @Verif
less_than_a_million_wrong :: lemma(x: Real) { ensures x < 1000000 }
square_grows_wrong :: lemma(x: Real) { ensures x * x >= x }
integer_half_wrong :: lemma(x: Real) { ensures x * (1/2) == x / 2 }
Point :: struct { x, y: Real }
other_point_wrong :: lemma(p: Point, x: Real) { requires p.x == x ensures Point{x, 0} == p }
nothing_between_wrong :: lemma(x, y: Real) {
	requires x < y
	ensures forall z: Real :: !(x < z && z < y)
}

// Right for every f32, and it says nothing about the number that has the square 2.
no_root :: lemma(x: f32) { ensures x * x != 2 }
no_root_at_all_wrong :: lemma() {
	use forall x: f32 :: no_root(x)
	ensures !(exists x: Real :: x * x == 2)
}
*/

// An equation in a requires says what the runs have to try.
// @Verif requires x == 1e20
// @Verif ensures result == 0
large_wrong :: proc(x: f64) -> f64 { return x + 1 }

// @Verif requires #Real x == 1e20
// @Verif ensures #Real result == x + 1
one_is_lost_wrong :: proc(x: f64) -> f64 { return x + 1 }

// @Verif requires #Real n == 7 && x == n + 0.5
// @Verif ensures result == 0
beside_an_int_wrong :: proc(n: int, x: f32) -> f32 { return x }

// Whoever has a max() of their own gets examples too: what the runs need is in the same package.
max :: proc(a, b: f64) -> f64 { return a if a > b else b }
min :: proc(a, b: f64) -> f64 { return a if a < b else b }

// @Verif ensures #Real result == a
largest_wrong :: proc(a, b: f64) -> f64 { return max(a, b) }

main :: proc() { }
