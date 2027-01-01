package binary_sqrt

// The root of r without a fraction, or of a fixed-point number: with r = x << 32 the result is the root of x with 16 bits after the point.

/* @Verif
requires 0 <= r && r < 1 << 61 && 0 < eps && eps < 1 << 32
ensures 0 <= result && Zahl(result) * result <= r && r < (Zahl(result) + eps) * (result + eps)
*/
square_root :: proc(r, eps: int) -> int {
	if eps > r / eps do return 0
	low := square_root(r, 2 * eps)
	return low + eps if (low + eps) * (low + eps) <= r else low
}

/* @Verif
// The original is about real numbers, which no computer has. There eps can be as small as one likes, and n says how often it is doubled.
root :: func(r, eps: Real, n: Nat) -> Real {
	low := root(r, 2 * eps, n - 1)
	0 if n == 0 else low + eps if (low + eps) * (low + eps) <= r else low
}
power :: func(n: Nat) -> Nat { 1 if n == 0 else 2 * power(n - 1) }

is_near :: pred(root, r, eps: Real) -> bool { 0 <= root && root * root <= r && r < (root + eps) * (root + eps) }

root_is_near :: lemma(r, eps: Real, n: Nat) {
	requires r >= 0 && eps > 0 && eps * power(n) > r && eps * power(n) >= 1
	ensures is_near(root(r, eps, n), r, eps)
	assert n > 0 ==> is_near(root(r, 2 * eps, n - 1), r, 2 * eps)
}
*/
