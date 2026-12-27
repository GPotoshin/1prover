package finite_tarski

// Tarski's fixed point theorem on a finite chain (Why3 gallery, examples/finite_tarski.mlw, module Tarski_while).
//
// Why3 states it for a partial order with a finite set 'a', an element 'e' below everything and a monotone f: then the
// iteration x := f x from e stops at a fixpoint that is below every other one. odin-prover clauses have no order relations and
// no sets with a cardinal, so the port keeps the chain 0 <= 1 <= ... <= len(f) - 1, where 'f' is a monotone map given as
// an array, and the iteration of the while loop is the port of the program. 'b := remove !x !b' (the ghost set whose
// cardinal the variant is) has no counterpart: the bound is on the position in the chain instead.

/* @Verif
// f maps the chain into itself
bounded :: pred(f: []int) -> bool { forall i in 0..<len(f) :: 0 <= f[i] && f[i] < len(f) }

// f is monotone on the chain
monotone :: pred(f: []int) -> bool { forall i in 0..<len(f), j in 0..<len(f) :: i <= j ==> f[i] <= f[j] }

// Every element is below its image ('rel x (f x)' of the Why3 proof)
increasing :: pred(f: []int, x: Zahl) -> bool { 0 <= x && x < len(f) && x <= f[x] }

is_fixpoint :: pred(f: []int, x: Zahl) -> bool { 0 <= x && x < len(f) && f[x] == x }

// e is below everything, which here is the least element of the chain
is_least :: pred(e: Zahl) -> bool { e == 0 }
*/

/* @Verif
requires len(f) > 0 && bounded(f) && monotone(f) && increasing(f, 0)
ensures is_fixpoint(f, result)
ensures forall y in 0..<len(f) :: is_fixpoint(f, y) ==> result <= y
*/
least_fix_point :: proc(f: []int) -> int {
	x := 0
	/* @Verif
	invariant 0 <= x && x < len(f)
	invariant increasing(f, x)
	decreases len(f) - x
	*/
	for f[x] != x {
		x = f[x]
	}
	return x
}

// The same iteration with an explicit step count, as Why3's 'aux' with the cardinal of the set still to visit.
/* @Verif
requires len(f) > 0 && bounded(f) && monotone(f) && increasing(f, from) && 0 <= from && from < len(f)
ensures is_fixpoint(f, result)
ensures result >= from
decreases len(f) - from
*/
step_to_fix_point :: proc(f: []int, from: int) -> int {
	if f[from] == from do return from
	return step_to_fix_point(f, f[from])
}
