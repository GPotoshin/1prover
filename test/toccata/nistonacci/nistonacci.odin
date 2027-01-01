package nistonacci

// Nistonacci: a toy variant of Fibonacci (Why3 gallery, examples/nistonacci.mlw), nist(n) = nist(n-2) + 2*nist(n-1).
// The Why3 program keeps two references and carries an invariant about both of them; this is the same loop.

/* @Verif
nist :: func(n: int) -> int { decreases n  n if n < 2 else nist(n - 2) + 2 * nist(n - 1) }
*/

/* @Verif
requires 0 <= n
ensures result == nist(n)
*/
nistonacci :: proc(n: int) -> int {
	x, y := 0, 1
	/* @Verif
	invariant x == nist(i) && (i < n ==> y == nist(i + 1))
	*/
	for i in 0..<n {
		tmp := x
		x = y
		y = tmp + 2*y
	}
	return x
}
