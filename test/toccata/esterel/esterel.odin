package esterel

import "base:intrinsics"

/*
Sets of return codes in the Esterel compiler, translated from WhyML:
https://toccata.gitlabpages.inria.fr/toccata/gallery/esterel.en.html

An instruction returns a code, and a parallel one the greatest code of its two branches. If the analysis only knows
which codes the branches can return, two sets p and q, then the parallel one can return { max(x, y) | x in p, y in q }.
Georges Gonthier found out how to calculate that with a few operations on bits: (p | q) & (p | -p) & (q | -q).
*/

Codes :: distinct bit_set[0..<64; u64]

// The lowest code, or 64 if there is none
lowest :: proc(codes: Codes) -> int {
	return int(intrinsics.count_trailing_zeros(transmute(u64)codes))
}

// All of the codes from the lowest one on. That is p | -p.
/* @Verif
ensures forall x in 0..<64 :: x in result == (x >= lowest(codes))
ensures forall x in 0..<64 :: x in result == (exists y in 0..=x :: y in codes)
*/
from_lowest :: proc(codes: Codes) -> Codes {
	bits := transmute(u64)codes
	return transmute(Codes)(bits | -bits)
}

// The greatest ones of all pairs
/* @Verif
ensures forall x in 0..<64 :: x in result == ((x in p || x in q) && x >= max(lowest(p), lowest(q)))
ensures forall x in 0..<64 :: x in result == (exists y in 0..=x, z in 0..=x :: y in p && z in q && x == max(y, z))
*/
greatest_of_pairs :: proc(p, q: Codes) -> Codes {
	return (p | q) & from_lowest(p) & from_lowest(q)
}
