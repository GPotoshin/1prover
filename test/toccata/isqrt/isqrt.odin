package isqrt

// Integer square root (Why3 gallery, examples/isqrt.mlw). The entry has two implementations, kept here side by side:
// the Simple one counts up with the identity (n+1)^2 = n^2 + 2n + 1, and the Newton one halves a bracket around the
// root. Both meet the same specification, Why3's isqrt_spec: res >= 0, res^2 <= x and x < (res+1)^2.
//
// The Why3 ints are unbounded, so the lemmas about sqr are stated over Zahl, which is an exact integer.

/* @Verif
sqr :: pred(x: Zahl) -> Zahl { x * x }

isqrt_spec :: pred(x, res: Zahl) -> bool { res >= 0 && sqr(res) <= x && x < sqr(res + 1) }

sqr_non_neg :: lemma(x: Zahl) { ensures sqr(x) >= 0 }

sqr_increasing :: lemma(x, y: Zahl) { requires 0 <= x && x <= y ensures sqr(x) <= sqr(y) }

sqr_sum :: lemma(x, y: Zahl) { ensures sqr(x + y) == sqr(x) + 2 * x * y + sqr(y) }
*/

/* @Verif
// x bounds 2 * count + 1 and the running sum, which is why the original needs no bound at all: its int is unbounded.
requires 0 <= x && x <= 1_000_000_000
ensures isqrt_spec(x, result)
*/
isqrt :: proc(x: int) -> int {
	count, sum := 0, 1
	/* @Verif
	invariant count >= 0
	invariant x >= sqr(count)
	invariant sum == sqr(count + 1)
	use sqr_sum(count, 1)
	decreases x - count
	*/
	for sum <= x {
		count += 1
		sum += 2 * count + 1
	}
	return count
}

/* @Verif
// Why3's ints are unbounded, so 1 + x is exact there; in Odin x must leave room for it.
requires 0 <= x && x < max(int)
ensures isqrt_spec(x, result)
*/
isqrt_by_newton :: proc(x: int) -> int {
	if x == 0 do return 0
	if x <= 3 do return 1
	y, z := x, (1 + x) / 2
	/* @Verif
	invariant z > 0 && y > 0
	invariant z == (x / y + y) / 2
	invariant x < sqr(y + 1)
	invariant x < sqr(z + 1)
	decreases y
	*/
	for z < y {
		y = z
		z = (x / z + z) / 2
		// Why3 proves x < sqr(z + 1) here with a hand-written chain of inequalities, quoted in the comments there.
	}
	return y
}
