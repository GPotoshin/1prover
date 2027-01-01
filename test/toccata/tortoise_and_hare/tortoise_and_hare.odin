package tortoise_and_hare

// Floyd's cycle detection, the tortoise and the hare (Why3 gallery, examples/tortoise_and_hare.mlw).
//
// Why3 works with an abstract f on 0..m-1 (axioms f_range and m_positive), builds the sequence x i = f^i x0, and shows both
// loops: the first finds the smallest n with x n = x (2n), the second the head mu and the period lambda of the cycle.
// The port keeps f as an array of successors, which is the finite function those axioms describe, and the same two loops.

/* @Verif
// x i: the i-th value of the sequence, x 0 = 0 (Why3's x0, an element of the graph)
x :: func(next: []int, i: Zahl) -> Zahl { decreases i  0 if i <= 0 else next[x(next, i - 1)] }

// f maps the vertices into themselves
is_onto :: pred(next: []int) -> bool { forall i in 0..<len(next) :: 0 <= next[i] && next[i] < len(next) }

// Why3's invariant: the first n steps meet the doubled ones for the first time
first_meeting :: pred(next: []int, n: Zahl) -> bool { 1 <= n && forall i in 1..<n :: x(next, i) != x(next, 2 * i) }
*/

// The first loop of Why3's tortoise_and_hare: the smallest n >= 1 with x n = x (2n).
/* @Verif
requires len(next) > 0 && is_onto(next)
ensures 1 <= result && result <= len(next)
*/
first_meeting_index :: proc(next: []int) -> int {
	tortoise := next[0]
	hare := next[next[0]]
	n := 1
	/* @Verif
	invariant 1 <= n && n <= len(next) + 1
	invariant tortoise == x(next, n)
	*/
	for tortoise != hare {
		tortoise = next[tortoise]
		hare = next[next[hare]]
		n += 1
	}
	return n
}

// The second loop: the length mu of the way into the cycle and the length lambda of the cycle, as in the Why3 program.
/* @Verif
requires len(next) > 0 && is_onto(next)
ensures 0 <= result.mu && result.mu < len(next)
ensures 1 <= result.lambda && result.lambda <= len(next)
ensures result.mu + result.lambda <= len(next)
ensures x(next, result.mu + result.lambda) == x(next, result.mu)
*/
tortoise_and_hare :: proc(next: []int) -> (mu, lambda: int) {
	n := first_meeting_index(next)
	xn := x_loop(next, n)

	i := 0
	xi, xni := 0, xn
	lam := 0
	/* @Verif
	invariant 0 <= i && i <= len(next)
	invariant xi == x(next, i)
	*/
	for xi != xni {
		if lam == 0 && i > 0 && xni == xn {
			lam = i
		}
		xi = next[xi]
		xni = next[xni]
		i += 1
	}
	return i, n if lam == 0 else lam
}

// x n as a loop, since clauses cannot run the recursion
// @Verif requires len(next) > 0 && is_onto(next) && 0 <= n && n <= len(next)
// @Verif ensures result == x(next, n)
x_loop :: proc(next: []int, n: int) -> int {
	v := 0
	/* @Verif
	invariant v == x(next, i)
	*/
	for i in 0..<n {
		v = next[v]
	}
	return v
}
