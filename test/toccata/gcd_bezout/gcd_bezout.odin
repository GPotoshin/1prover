package gcd_bezout

/* @Verif
gcd :: func(a, b: Zahl) -> Zahl { a if b <= 0 else gcd(b, a % b) }

requires x >= 0 && y >= 0
ensures result == gcd(x, y) && exists a, b: Zahl :: a * x + b * y == result
*/
gcd :: proc(x, y: int) -> int {
	x, y := x, y
	for y > 0 do x, y = y, x % y
	return x
}
