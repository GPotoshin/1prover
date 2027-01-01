package eps_line2

// KB3D, an avionics example (Boldo): a decision that is -1 or 1, from two scalar products that are compared with a tolerance.
// The C contract talks about \exact(x), and here the clauses are @Real for that: the decision is right for the exact products,
// although the code rounds them, because the tolerance is larger than all of the rounding errors together. It is
// 0x1.90641p-45 = 4.4452316176959994e-14, written in decimal because Odin has no hex float literals.

/* @Verif @Real
l_sign :: func(x: Real) -> int { 1 if x >= 0 else -1 }
*/

/* @Verif
ensures result == (1 if x > e2 else -1 if x < e1 else 0)
*/
sign :: proc(x, e1, e2: f64) -> int {
	if x > e2 {
		return 1
	}
	if x < e1 {
		return -1
	}
	return 0
}

/* @Verif @Real
requires abs(sx) <= 100 && abs(sy) <= 100 && abs(vx) <= 1 && abs(vy) <= 1
ensures -1 <= result && result <= 1
ensures result != 0 ==> result == l_sign(sx*vx + sy*vy) * l_sign(sx*vy - sy*vx)
*/
eps_line :: proc(sx, sy, vx, vy: f64) -> int {
	s1 := sign(sx*vx + sy*vy, -4.4452316176959994e-14, 4.4452316176959994e-14)
	s2 := sign(sx*vy - sy*vx, -4.4452316176959994e-14, 4.4452316176959994e-14)
	return s1*s2
}
