package mccarthy

/*
McCarthy's 91 function, Why3 gallery entry `mccarthy`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mccarthy.en.html), modules McCarthy91 and
McCarthyWithGhostMonitor.

The function is famous because it is not primitive recursive in the obvious way: on n <= 100 it calls
itself twice, and yet it always returns 91. The module McCarthyWithGhostMonitor programs the same loop
with a ghost program counter and is not ported here: Odin has no `val ref` of a global that a procedure
may write without taking it as a parameter, and there is no ghost state to observe it with.
*/

// The mathematical answer: 91 below 101, and n - 10 above it.
/* @Verif
spec :: pred(x: Zahl) -> Zahl { 91 if x <= 100 else x - 10 }
*/

// The direct translation. It descends only on `n <= 100`, where `101 - n` is at least 1.
/* @Verif
requires -1000000000 <= n && n <= 1000000000
decreases 101 - n
ensures result == spec(n)
*/
f91 :: proc(n: int) -> int {
	if n <= 100 do return f91(f91(n + 11))
	return n - 10
}

// Tail-recursive version: one recursive call, and the rest is the loop condition. Why3 writes the loop
// as a `while`; in Odin a `for` with only a condition is the same loop.
/* @Verif
requires -1000000000 <= n0 && n0 <= 1000000000
decreases 101 - n0
ensures result == spec(n0)
*/
f91_tco :: proc(n0: int) -> int {
	n := n0
	// The invariant is Why3's: either nothing has happened yet because n0 was already above 100, or
	// the loop has walked n up into [n0, 101].
	/* @Verif
	invariant (n == n0 && n0 > 100) || (n0 <= n && n <= 101)
	decreases 101 - n
	*/
	for n <= 100 {
		n = f91_tco(n + 11)
	}
	return n - 10
}

// `iter spec e n` in Why3 is spec applied e times to n, so the counter e is the depth of the
// recursion that is still owed. The loop is done when nothing is owed.
/* @Verif
iter_spec :: pred(e: Zahl, n: Zahl) -> Zahl { n if e <= 0 else iter_spec(e - 1, spec(n)) }

// Everything at or below 101 is 91 after one step, so it stays 91 however many steps are still owed.
reaches_91 :: lemma(e: Zahl, n: Zahl) { requires 1 <= e && n <= 101 ensures iter_spec(e, n) == 91 }
*/

// Nothing is recursive here, the e counter stands in for the stack.
/* @Verif
requires -1000000000 <= n0 && n0 <= 1000000000
ensures result == spec(n0)
*/
f91_nonrec :: proc(n0: int) -> int {
	e := 1
	n := n0
	/* @Verif
	invariant e >= 0 && iter_spec(e, n) == spec(n0)
	decreases 101 - n + 10 * e, e
	*/
	for e > 0 {
		if n > 100 {
			n -= 10
			e -= 1
		} else {
			n += 11
			e += 1
		}
	}
	return n
}
