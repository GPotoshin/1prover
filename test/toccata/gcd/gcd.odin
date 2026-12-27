package gcd

// The greatest common divisor in three ways. d is a common divisor and also a sum of multiples of u and v, so any other divisor of both divides d.
/* @Verif
divides :: pred(d, n: Zahl) -> bool { exists k: Zahl :: n == d * k }
is_gcd :: pred(d, u, v: Zahl) -> bool { d >= 0 && divides(d, u) && divides(d, v) && exists a, b: Zahl :: a * u + b * v == d }
greatest :: lemma(d, u, v, e: Zahl) { requires is_gcd(d, u, v) && divides(e, u) && divides(e, v) ensures divides(e, d) }
*/

// @Verif requires u >= 0 && v >= 0
// @Verif ensures is_gcd(result, u, v)
euclid :: proc(u, v: int) -> int { return u if v == 0 else euclid(v, u % v) }

// @Verif requires u >= 0 && v >= 0
// @Verif ensures is_gcd(result, u, v)
euclid_by_loop :: proc(u, v: int) -> int {
	u, v := u, v
	for v != 0 do u, v = v, u % v
	return u
}

// Without a division, only with halves
// @Verif requires u >= 0 && v >= 0
// @Verif ensures is_gcd(result, u, v)
// @Verif decreases v, u
binary_gcd :: proc(u, v: int) -> int {
	switch {
	case v > u:                    return binary_gcd(v, u)
	case v == 0:                   return u
	case u % 2 == 0 && v % 2 == 0: return 2 * binary_gcd(u / 2, v / 2)
	case u % 2 == 0:               return binary_gcd(u / 2, v)
	case v % 2 == 0:               return binary_gcd(u, v / 2)
	}
	return binary_gcd((u - v) / 2, v)
}
