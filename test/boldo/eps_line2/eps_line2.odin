package eps_line2

// KB3D, an avionics example (Boldo): a decision that is -1 or 1, from two scalar products that are compared with a tolerance.
// This is the example where odin-prover's vocabulary is enough: the C contract talks about \exact(x), and with a float as a real
// number \exact(x) is x, so the whole contract becomes a statement in the terms of the program. The tolerance is
// 0x1.90641p-45 = 4.4452316176959994e-14, written in decimal because Odin has no hex float literals.

/* @Verif
l_sign :: pred(x: f64) -> int { 1 if x >= 0 else -1 }
*/

/* @Verif
requires e1 <= 0 && 0 <= e2
ensures (-1 <= result && result <= 1) && (result != 0 ==> result == l_sign(x))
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

/* @Verif
requires abs(sx) <= 100 && abs(sy) <= 100 && abs(vx) <= 1 && abs(vy) <= 1
ensures -1 <= result && result <= 1
ensures result != 0 ==> result == l_sign(sx*vx + sy*vy) * l_sign(sx*vy - sy*vx)
*/
eps_line :: proc(sx, sy, vx, vy: f64) -> int {
	s1 := sign(sx*vx + sy*vy, -4.4452316176959994e-14, 4.4452316176959994e-14)
	s2 := sign(sx*vy - sy*vx, -4.4452316176959994e-14, 4.4452316176959994e-14)
	return s1*s2
}
