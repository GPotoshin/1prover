package isqrt_von_neumann

// The von Neumann square root on machine integers (Why3 gallery, examples/isqrt_von_neumann.mlw). The entry proves the
// same program three times, for 16, 32 and 64 bit words (bv.BV16, BV32, BV64); the 32-bit one, VonNeumann32, is the one
// ported, with its constants 0x40000000 and 0x8000. The bits come off two at a time; res holds the root of the part
// already done, scaled.
//
// Why3's ghost variables (m, bits_g, res_g) are ordinary numbers here, and its bv arithmetic (add, mul, lsr mod 2^32)
// is written over Zahl, an exact integer: for 32-bit input none of these values reaches the word size, so the two
// readings agree. Where the original writes ule/ult, the clauses below use <= and <.

/* @Verif
pow2 :: pred(n: Nat) -> Zahl { 1 if n == 0 else 2 * pow2(n - 1) }

sqr :: pred(x: Zahl) -> Zahl { x * x }

// Why3's is_pow2 x n (bw_and x (pred (pow2 n)) = 0) says res_g is a multiple of 2^n. It is kept as a comment, not as a
// clause with an existential: with it the run did not finish in a quarter of an hour, and without it the run does.
is_pow2 :: pred(x: Zahl, n: Zahl) -> bool { exists k: Zahl :: x == k * pow2(n) }
*/

/* @Verif
ensures sqr(Zahl(result)) <= Zahl(x) && Zahl(x) < sqr(Zahl(result) + 1)
*/
isqrt32 :: proc(x: u32) -> u32 {
	num := x
	bits := u32(0x40000000)
	res := u32(0)
	m := u32(16) // ghost in the original
	bits_g := u32(0x8000) // ghost: 2^(m-1)
	res_g := u32(0) // ghost: res / 2^m
	/* @Verif
	invariant m <= 16
	invariant Zahl(bits_g) == (0 if m == 0 else pow2(Zahl(m) - 1))
	invariant Zahl(bits) == sqr(Zahl(bits_g))
	invariant Zahl(res_g) < 65536
	invariant Zahl(res) == Zahl(res_g) * pow2(Zahl(m))
	invariant Zahl(num) <= Zahl(x)
	invariant Zahl(x) - Zahl(num) == sqr(Zahl(res_g))
	invariant Zahl(x) < sqr(Zahl(res_g) + pow2(Zahl(m)))
	decreases Zahl(bits)
	*/
	for bits != 0 {
		// Why3: assert { !m <> (0:t) }, then ghost m := pred !m
		m -= 1
		b := res | bits
		res = res >> 1
		if num >= b {
			num -= b
			res = res | bits
			res_g += bits_g
		}
		bits = bits >> 2
		bits_g = bits_g >> 1
	}
	return res
}
