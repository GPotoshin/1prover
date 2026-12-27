package cubic_root

// Integer cubic root (Why3 gallery, examples/cubic_root.mlw): the largest b with b^3 <= x. The three variables walk the
// identity (b+1)^3 = b^3 + 3b^2 + 3b + 1: y is b^3, a is b^2, and the step adds 3a + 3b + 1 to y, 2b + 1 to a, and 1
// to b.

/* @Verif
cube :: pred(x: Zahl) -> Zahl { x * x * x }
*/

/* @Verif
requires x >= 0 && x <= 1_000_000_000
ensures cube(result - 1) <= x && x < cube(result)
*/
cubic_root :: proc(x: int) -> int {
	a, b, y := 1, 1, 1
	/* @Verif
	invariant cube(b - 1) <= x
	invariant y == cube(b)
	invariant a == b * b
	decreases x - y
	*/
	for y <= x {
		y += 3 * a + 3 * b + 1
		a += 2 * b + 1
		b += 1
	}
	return b
}
