package sf

// The little programs of "Software Foundations", which are all about one or two variables and a loop: subtraction up to
// zero, addition by counting up, parity, square root, factorial, and two walks along a list.
//
// Why3 has mutable references for the variables. Odin has no reference to an int that odin-prover can verify, so a program that
// changes its two variables takes them by value and gives their new values back. The clauses are the original's, with the
// results in place of `!x` and the arguments in place of `old !x`.

/* @Verif
// The parity of a number, as Why3's inductive `even int` says it.
even :: pred(x: Zahl) -> bool { x == 0 || (0 <= x && even(x - 2)) }

// The factorial, from the two axioms `fact 0 = 1` and `fact n = n * fact (n - 1)`.
fact :: pred(n: Zahl) -> Zahl { 1 if n <= 0 else n * fact(n - 1) }

fact_bound :: lemma(n: Zahl) {
	requires 0 <= n && n <= 12
	ensures 1 <= fact(n) && fact(n) <= fact(12)
	decreases n
}

even_noneg :: lemma(x: Zahl) { requires even(x) ensures 0 <= x }
even_not_odd :: lemma(x: Zahl) { requires even(x) && even(x + 1) ensures false }
*/

// Slow subtraction: x is taken away from z one at a time.

// @Verif requires x >= 0
// @Verif ensures x2 == 0 && z2 == z - x
slow_subtraction :: proc(x, z: int) -> (x2, z2: int) {
	x2, z2 = x, z
	/* @Verif
	invariant 0 <= x2 && z2 - x2 == z - x
	decreases x2
	*/
	for x2 != 0 {
		z2 -= 1
		x2 -= 1
	}
	return
}

// @Verif requires x >= 0
// @Verif ensures x2 == 0
reduce_to_zero :: proc(x: int) -> (x2: int) {
	x2 = x
	// @Verif invariant x2 >= 0
	for x2 != 0 do x2 -= 1
	return
}

// Slow addition: one at a time the other way.

// @Verif requires x >= 0
// @Verif ensures x2 == 0 && z2 == z + x
slow_addition :: proc(x, z: int) -> (x2, z2: int) {
	x2, z2 = x, z
	/* @Verif
	invariant 0 <= x2 && z2 + x2 == z + x
	decreases x2
	*/
	for x2 != 0 {
		z2 += 1
		x2 -= 1
	}
	return
}

// Parity: y ends up 0 for an even number and 1 for an odd one.

// @Verif requires x >= 0
// @Verif ensures (y2 == 0) == even(x)
parity :: proc(x: int) -> (x2, y2: int) {
	x2, y2 = x, 0
	/* @Verif
	invariant 0 <= x2 && ((y2 == 0 && even(x - x2)) || (y2 == 1 && even(x - x2 + 1)))
	decreases x2
	*/
	for x2 != 0 {
		y2 = 1 - y2
		x2 -= 1
	}
	return
}

// @Verif requires x >= 0 && x <= max(int) / 4
// @Verif ensures z2 * z2 <= x && x < (z2 + 1) * (z2 + 1)
sqrt :: proc(x: int) -> (z2: int) {
	z2 = 0
	/* @Verif
	invariant 0 <= z2 && z2 * z2 <= x
	decreases x - z2 * z2
	*/
	for (z2 + 1) * (z2 + 1) <= x {
		z2 += 1
	}
	return
}

// @Verif requires x >= 0 && x <= 12
// @Verif ensures y2 == fact(x)
factorial :: proc(x: int) -> (y2, z2: int) {
	y2, z2 = 1, x
	/* @Verif
	invariant 0 <= z2 && z2 <= x && 1 <= y2 && Zahl(y2) * fact(z2) == fact(x)
	decreases z2
	*/
	for z2 != 0 {
		// @Verif use fact_bound(x)
		// @Verif use fact_bound(z2 - 1)
		// @Verif assert Zahl(y2) * z2 <= fact(x)
		y2 *= z2
		z2 -= 1
	}
	return
}

// Two walks along a list. Why3 has head and tail as val functions with a Some result; here the two fields are read
// directly.

List :: struct($T: typeid) {
	first: T,
	rest:  ^List(T),
}

/* @Verif
sum :: pred(l: ^List(int)) -> Zahl { 0 if l == nil else l.first + sum(l.rest) }
nodes :: pred(l: ^List($T)) -> Nat { 0 if l == nil else 1 + nodes(l.rest) }
member :: pred(y: int, l: ^List(int)) -> bool { l != nil && (l.first == y || member(y, l.rest)) }

// Every sum of a prefix stays in an int, which Why3 never has to say: its ints have no bounds.
fits :: pred(l: ^List(int), acc: Zahl) -> bool {
	l == nil || (min(int) / 4 <= acc + l.first && acc + l.first <= max(int) / 4 && fits(l.rest, acc + l.first))
}
*/

// @Verif requires fits(l, 0)
// @Verif ensures y == sum(l)
list_sum :: proc(l: ^List(int)) -> (y: int) {
	/* @Verif
	invariant y + sum(node) == sum(l)
	invariant nodes(node) <= nodes(l)
	*/
	for node := l; node != nil; node = node.rest {
		y = y + node.first
	}
	return
}

// @Verif ensures result == (x == y)
eq :: proc(x, y: int) -> bool {
	return x == y
}

// @Verif ensures (z == 1) == member(y, x)
list_member :: proc(x: ^List(int), y: int) -> (z: int) {
	/* @Verif
	invariant nodes(node) <= nodes(x)
	invariant member(y, node) ==> member(y, x)
	invariant (z == 1 && member(y, x)) || (z == 0 && (member(y, x) ==> member(y, node)))
	*/
	for node := x; node != nil; node = node.rest {
		if eq(y, node.first) do z = 1
	}
	return
}
