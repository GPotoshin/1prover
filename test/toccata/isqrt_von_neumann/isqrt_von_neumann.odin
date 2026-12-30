package isqrt_von_neumann

// The von Neumann square root on machine integers (Why3 gallery, examples/isqrt_von_neumann.mlw). The entry proves the
// same program three times, for 16, 32 and 64 bit words (bv.BV16, BV32, BV64); the 32-bit one, VonNeumann32, is the one
// ported, with its constants 0x40000000 and 0x8000. The bits come off two at a time; res holds the root of the part
// already done, scaled.
//
// Keep the u32 interface and do the scaled arithmetic in a wider int.
// Halving and quartering nonnegative values remove the same bits as
// logical shifts. Adding a trial bit avoids a bitwise disjointness proof.
// The loop also tracks the unscaled root res_g and its next bit bits_g.

/* @Verif
pow2 :: pred(n: Nat) -> Zahl { 1 if n == 0 else 2 * pow2(n - 1) }

sqr :: pred(x: Zahl) -> Zahl { x * x }

place :: pred(m: Zahl) -> Zahl { 0 if m <= 0 else pow2(m-1) }

shift :: lemma(m: Zahl) {
	requires 1 <= m && m <= 16
	assert m > 1 ==> place(m) == 2 * place(m-1)
	ensures 1 <= place(m) && place(m) <= 32768
	ensures pow2(m) == 2 * place(m)
	ensures place(m) / 2 == place(m-1)
	ensures sqr(place(m)) / 4 == sqr(place(m-1))
	decreases m
}

trial :: lemma(x, num, res, root, h: Zahl) {
	requires 0 <= x && x < 4294967296 && 0 <= root && root < 65536 && 1 <= h && h <= 32768
	requires res == 2 * root * h && num == x - sqr(root) && num >= 0
	requires x < sqr(root + 2*h)
	assert sqr(root + h) == sqr(root) + res + sqr(h)
	ensures res / 2 == root * h
	ensures res / 2 + sqr(h) == (root + h) * h
	ensures res + sqr(h) < max(int)
	ensures num < res + sqr(h) ==> x < sqr(root + h)
	ensures num >= res + sqr(h) ==> num - (res + sqr(h)) == x - sqr(root + h) && root + h < 65536
}
*/

/* @Verif
requires 0 <= x && x < 4294967296
ensures 0 <= result && result < 65536 && sqr(result) <= x && x < sqr(Zahl(result) + 1)
*/
root_of_word :: proc(x: int) -> int {
	num := x
	bits := 0x40000000
	res := 0
	m, bits_g, res_g := 16, 0x8000, 0
	/* @Verif
	invariant 0 <= m && m <= 16
	invariant bits_g == place(m) && bits == sqr(bits_g)
	invariant 0 <= res_g && res_g < 65536
	invariant res == Zahl(res_g) * pow2(m)
	invariant 0 <= num && x - num == sqr(res_g)
	invariant x < sqr(Zahl(res_g) + pow2(m))
	decreases m
	*/
	for bits != 0 {
		// @Verif use shift(m)
		// @Verif use trial(x, num, res, res_g, bits_g)
		m -= 1
		b := res + bits
		res /= 2
		if num >= b {
			num -= b
			res += bits
			// @Verif assert Zahl(res_g) + bits_g < 65536
			res_g += bits_g
		}
		bits /= 4
		bits_g /= 2
	}
	// @Verif use shift(m)
	return res
}

/* @Verif
ensures sqr(Zahl(result)) <= Zahl(x) && Zahl(x) < sqr(Zahl(result) + 1)
*/
isqrt32 :: proc(x: u32) -> u32 {
	return u32(root_of_word(int(x)))
}
