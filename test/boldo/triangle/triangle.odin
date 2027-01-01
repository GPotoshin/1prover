package triangle

import "core:math"

// Area of a triangle, needle-like ones included: Kahan's algorithm (Boldo, Goldberg's bound improved).
// The C contract is `requires 0 <= c <= b <= a && a <= b + c && a <= 0x1p255;
// ensures 0x1p-513 < \result ==> \abs(\result - S(a,b,c)) <= (4.75*0x1p-53 + 33*0x1p-106)*S(a,b,c)`, with
// S(a,b,c) = sqrt(s*(s-a)*(s-b)*(s-c)) and s = (a+b+c)/2. What is proved here is why the algorithm works: a - b has no error at
// all, and each of the four factors has a small one relative to itself. That the errors of a product add up is still missing.

EPS :: 1.0 / (1 << 53)

/* @Verif @Real
is_sorted_triangle :: pred(a, b, c: f64) -> bool { 0 <= c && c <= b && b <= a && a <= b + c && a <= 1e70 }
*/

/* @Verif @Real
requires is_sorted_triangle(a, b, c)
ensures abs(result[0] - (a + (b + c))) <= 2.1 * EPS * (a + (b + c))
ensures abs(result[1] - (a + (b - c))) <= 2.1 * EPS * (a + (b - c))
ensures abs(result[2] - (c + (a - b))) <= EPS * (c + (a - b))
ensures abs(result[3] - (c - (a - b))) <= EPS * (c - (a - b))
*/
factors :: proc(a, b, c: f64) -> [4]f64 {
	return {a + (b + c), a + (b - c), c + (a - b), c - (a - b)}
}

/* @Verif @Real
requires is_sorted_triangle(a, b, c)
ensures result >= 0
*/
triangle :: proc(a, b, c: f64) -> f64 {
	return 0.25*math.sqrt((a + (b + c)) * (a + (b - c)) * (c + (a - b)) * (c - (a - b)))
}
