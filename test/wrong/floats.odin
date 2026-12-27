package wrong

// What is wrong because a float is rounded. The examples for these have to be true ones, without NaN and infinity.

/* @Verif
one_more_wrong :: lemma(x: f64) { ensures x + 1 > x }
there_and_back_wrong :: lemma(x, y: f64) { ensures (x + y) - y == x }
written_number_wrong :: lemma(x: f64) { ensures x != 1.75 }
eighth_wrong :: lemma(x: f64) { requires x == 1000 ensures x / 8 == 126 }
*/

// @Verif ensures result == 0.3
tenths_wrong :: proc() -> f64 { a, b: f64 = 0.1, 0.2; return a + b }

// @Verif requires y != 0 ensures result * y == x
divided_wrong :: proc(x, y: f64) -> f64 { return x / y }

// @Verif requires n >= 0 && n < 100 ensures result == f64(n) / 10
sum_of_tenths_wrong :: proc(n: int) -> (result: f64) {
	for i in 0..<n do result += 0.1
	return
}

// It gets so small that it is 0.
// @Verif requires x > 0 ensures result > 0
fourth_power_wrong :: proc(x: f64) -> f64 { y := x * x; return y * y }
