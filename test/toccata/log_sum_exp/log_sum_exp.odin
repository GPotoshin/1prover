package log_sum_exp

import "core:math"

/*
How exact is a log-sum-exp that is calculated with f64? After "Accuracy of Log-Sum-Exp-based computations" by Claude Marché and
Paul Bonnot in the Toccata gallery. Everywhere here 'result' is the float that the machine calculates, and the clauses compare it with
the exact formula in real numbers.
*/

EPS :: 1.0 / (1 << 53) // how far a sum of two floats can be from the exact one, relative to it
EXP :: 1.0 / (1 << 52) // the same for math.exp and math.ln
LOG2 :: 1.0 / (1 << 50) // and for math.log2
GAUSS :: 1.0 / (1 << 39) // and for gaussian()

/* @Verif
sum :: pred(a: []f64, n: int) -> Real {
	0 if n <= 0 else sum(a, n - 1) + a[n-1]
}
size :: pred(a: []f64, n: int) -> Real {
	decreases n
	0 if n <= 0 else size(a, n - 1) + abs(a[n-1])
}
exp_sum :: pred(a: []f64, n: int) -> Real {
	decreases n
	0 if n <= 0 else exp_sum(a, n - 1) + exp(a[n-1])
}
// of a sum of n numbers that aren't negative, if each of them has this error itself
sum_error :: pred(n: int, error: Real) -> Real { error + (n - 1) * EPS * (1 + error) }
*/

// @Verif ensures abs(result - sum(a, len(a))) <= (len(a) - 1) * EPS * size(a, len(a))
sum_of :: proc(a: []f64) -> f64 {
	total: f64
	for x in a do total += x
	return total
}

// @Verif requires forall i in 0..<len(a) :: abs(a[i]) <= 708
// @Verif ensures abs(result - exp_sum(a, len(a))) <= sum_error(len(a), EXP) * exp_sum(a, len(a))
sum_of_exp :: proc(a: []f64) -> f64 {
	total: f64
	for x in a do total += math.exp(x)
	return total
}

// @Verif requires 0 < len(a) && len(a) <= 1 << 50
// @Verif requires forall i in 0..<len(a) :: abs(a[i]) <= 708
// @Verif ensures abs(result - ln(exp_sum(a, len(a)))) <= EXP * abs(ln(exp_sum(a, len(a)))) - (1 + EXP) * ln(1 - sum_error(len(a), EXP))
log_sum_exp :: proc(a: []f64) -> f64 {
	return math.ln(sum_of_exp(a))
}

/* @Verif
square :: pred(x: Real) -> Real { x * x }
spread :: pred(x, y, rho: f64) -> Real { square(Real(abs(x)) + abs(y) + abs(rho)) }
gauss :: pred(x, y, rho: f64) -> Real { exp(-square(Real(x) + rho - y) / 2) }
gauss_sum :: pred(x: f64, a: []f64, rho: f64, n: int) -> Real {
	decreases n
	0 if n <= 0 else gauss_sum(x, a, rho, n - 1) + gauss(x, a[n-1], rho)
}
*/

// @Verif requires spread(x, y, rho) <= 1400
// @Verif ensures abs(result - gauss(x, y, rho)) <= GAUSS * gauss(x, y, rho)
gaussian :: proc(x, y, rho: f64) -> f64 {
	d := x + rho - y
	return math.exp(-(d * d) / 2)
}

// @Verif requires forall i in 0..<len(a) :: spread(x, a[i], rho) <= 1400
// @Verif ensures abs(result - gauss_sum(x, a, rho, len(a))) <= sum_error(len(a), GAUSS) * gauss_sum(x, a, rho, len(a))
density :: proc(x: f64, a: []f64, rho: f64) -> f64 {
	total: f64
	for y in a do total += gaussian(x, y, rho)
	return total
}

/* @Verif
// The exact terms of slse(), where m is the length of a. How far each one that is calculated can be from it, and the sums of these.
log_term :: pred(a: []f64, rho: f64, m, i: int) -> Real { log2(gauss_sum(a[i], a, rho, m)) }
log_error :: pred(a: []f64, rho: f64, m, i: int) -> Real {
	LOG2 * abs(log_term(a, rho, m, i)) + (1 + LOG2) * abs(log2(1 - sum_error(m, GAUSS)))
}
log_sum :: pred(a: []f64, rho: f64, m, n: int) -> Real {
	decreases n
	0 if n <= 0 else log_sum(a, rho, m, n - 1) + log_term(a, rho, m, n - 1)
}
log_size :: pred(a: []f64, rho: f64, m, n: int) -> Real {
	decreases n
	0 if n <= 0 else log_size(a, rho, m, n - 1) + abs(log_term(a, rho, m, n - 1))
}
log_errors :: pred(a: []f64, rho: f64, m, n: int) -> Real {
	decreases n
	0 if n <= 0 else log_errors(a, rho, m, n - 1) + log_error(a, rho, m, n - 1)
}
// the errors of the terms, and one of each addition relative to the size of all that is added
slse_error :: pred(a: []f64, rho: f64, m, n: int) -> Real {
	log_errors(a, rho, m, n) + (n - 1) * EPS * (log_size(a, rho, m, n) + log_errors(a, rho, m, n))
}
*/

// @Verif requires 0 <= i && i < len(a) && len(a) <= 1 << 50
// @Verif requires forall j in 0..<len(a) :: spread(a[i], a[j], rho) <= 1400
// @Verif ensures abs(result - log_term(a, rho, len(a), i)) <= log_error(a, rho, len(a), i)
log_density :: proc(i: int, a: []f64, rho: f64) -> f64 {
	return math.log2(density(a[i], a, rho))
}

// @Verif requires len(a) <= 1 << 50
// @Verif requires forall i in 0..<len(a), j in 0..<len(a) :: spread(a[i], a[j], rho) <= 1400
// @Verif ensures abs(result - log_sum(a, rho, len(a), len(a))) <= slse_error(a, rho, len(a), len(a))
slse :: proc(a: []f64, rho: f64) -> f64 {
	total: f64
	// @Verif invariant abs(total - log_sum(a, rho, len(a), i)) <= slse_error(a, rho, len(a), i)
	for i in 0..<len(a) do total += log_density(i, a, rho)
	return total
}
