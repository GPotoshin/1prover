package support

import "core:math"
import "core:math/rand"
import "core:testing"

// odin test running
// What is calculated twice in different ways is the same number, and nothing is further away from it than 'off'.
@(test)
test_exact_numbers :: proc(t: ^testing.T) {
	is_known :: proc() -> bool { defer ff.is_lost = false; return !ff.is_lost }
	is_near_zero :: proc(a: FF_Real) -> bool { return abs(ff_about(a)) <= a.off }
	for _ in 0..<100_000 {
		x, y, z := rand.float64_range(-10, 10), rand.float64_range(-1e-5, 1e5), rand.float64_range(-1e-20, 1e-3)
		a, b, c := ff_real(x), ff_real(y), ff_real(z)
		left, right := ff_times_real(ff_plus_real(a, b), c), ff_plus_real(ff_times_real(c, b), ff_times_real(a, c))
		testing.expect(t, left.off == 0 && right.off == 0 && ff_order(left, right) == 0 && is_known())
		testing.expect(t, ff_rounded(f64, ff_plus_real(a, b)) == x + y && is_known())
		testing.expect(t, ff_rounded(f64, ff_times_real(a, b)) == x * y && is_known())
		testing.expect(t, ff_rounded(f32, a) == f32(x) && is_known())
		quotient := ff_over_real(a, b)
		is_right := ff_rounded(f64, quotient) == x / y
		testing.expect(t, !is_known() || is_right)
		testing.expect(t, is_near_zero(ff_minus_real(ff_times_real(quotient, b), a)))
		root := ff_exact_sqrt(ff_exact_abs(b))
		is_right = ff_rounded(f64, root) == math.sqrt(abs(y))
		testing.expect(t, !is_known() || is_right)
		testing.expect(t, is_near_zero(ff_minus_real(ff_times_real(root, root), ff_exact_abs(b))))
		testing.expect(t, is_near_zero(ff_minus_real(ff_times_real(ff_exact_exp(a), ff_exact_exp(ff_with_other_sign(a))), ff_real(1))))
		testing.expect(t, is_near_zero(ff_minus_real(ff_exact_ln(ff_exact_exp(a)), a)))
		ff.is_lost = false
	}
}

@(test)
test_exact_integers_and_limits :: proc(t: ^testing.T) {
	defer ff.is_lost = false
	for n in ([]i128{0, 1, -1, i128(max(i64)), i128(min(i64)), 1 << 100 + 12345}) do for m in ([]i128{1, 77, -5}) {
		testing.expect(t, ff_order(ff_plus_real(ff_real(n), ff_real(m)), ff_real(n + m)) == 0 && !ff.is_lost)
	}
	testing.expect(t, ff_order(ff_real(max(i128)), ff_real(min(i128))) == 1 && !ff.is_lost)
	tenth := ff_near(transmute(u64)f64(0.1), transmute(u64)f64(-5.551115123125783e-18))
	testing.expect(t, ff_order(tenth, ff_real(f64(0.1))) == -1 && !ff.is_lost) // the float is a little more than 1/10
	testing.expect(t, ff_exact_same(ff_over_real(ff_real(1), ff_real(4)), 0.25) && !ff.is_lost)
	testing.expect(t, ff_exact_sum(1, 2) == 3 && ff_exact_same(ff_exact_sum(1, f64(0.5)), 1.5) && !ff.is_lost)
	// Whether log2(8) is 3 can't be said with a library function, and that is no counterexample.
	ff_order(ff_exact_log2(f64(8)), ff_real(3))
	testing.expect(t, ff.is_lost)
	ff.is_lost = false
	ff_order(ff_real(math.inf_f64(1)), ff_real(0))
	testing.expect(t, ff.is_lost)
}
