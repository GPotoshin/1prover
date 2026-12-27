package three_idem_ring

// Three idempotent rings are commutative (Why3 gallery, examples/three_idem_ring.mlw).
//
// The Why3 file has no program: it clones algebra.Ring, adds the axiom 'x * x * x = x', defines multiplication by an integer
// and proves commutativity with a long chain of lemmas, split through the characteristic 2 and the characteristic 3 parts.
// odin-prover has no axioms and no ring, so the port keeps the definitions as clauses over an integer and states the theorem
// there. What is missing is the generality: the proof in Why3 works for every ring, the clauses here say it for Z.

/* @Verif
// mul x n: multiplication of x by the integer n, as the ghost function of the Why3 file
mul :: pred(x: Zahl, n: Zahl) -> Zahl { decreases n  0 if n <= 0 else x + mul(x, n - 1) }

// null x n: x added to itself n times is zero
null :: pred(x: Zahl, n: Zahl) -> bool { mul(x, n) == 0 }

// The axiom ThreeIdem of the Why3 file: every element is idempotent... three times
three_idem :: pred(x: Zahl) -> bool { x * x * x == x }

// The theorem: two elements of such a ring commute.
commutative :: lemma(x, y: Zahl) {
	requires three_idem(x) && three_idem(y)
	ensures x * y == y * x
}

// null_mul_congr of the Why3 file, which the proof of the characteristic 2 part uses
null_mul_congr :: lemma(x, k, km: Zahl) {
	requires k > 0 && km > 0 && null(x, k)
	ensures mul(x, km + k) == mul(x, km)
}
*/

// The ghost function mul, as a program: x added to itself n times.
// @Verif requires 0 <= n && n <= 1000 && x >= 0 && x <= max(int) / (n + 1)
// @Verif ensures result == mul(x, n)
mul_by :: proc(x, n: int) -> int {
	r := 0
	/* @Verif
	invariant r == mul(x, i)
	invariant r >= 0
	*/
	for i in 0..<n {
		r += x
	}
	return r
}

// In the integers the idempotent elements are -1, 0 and 1, and they commute with everything.
// @Verif ensures result == x * y
product_is_commutative :: proc(x, y: int) -> int { return x * y }
