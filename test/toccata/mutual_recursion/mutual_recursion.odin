package mutual_recursion

// Two pairs of functions that call each other, each pair ending because a measure goes down: a counter and a flag, or two
// counters.

// @Verif requires 0 <= n
// @Verif decreases n, 1
f1 :: proc(n: int) -> int {
	if n == 0 do return 0
	return f2(n) + 1
}

// @Verif requires 1 <= n
// @Verif decreases n, 0
f2 :: proc(n: int) -> int {
	return 2 * f1(n - 1)
}

// The second pair is what is left of n after taking away what the other one returns: f is at least 1 and m is smaller than
// its argument, so both stay between 0 and n.

/* @Verif
requires 0 <= n
ensures (result == 1) if n == 0 else (1 <= result && result <= n)
decreases n, 1
*/
f :: proc(n: int) -> int {
	if n == 0 do return 1
	return n - m(f(n - 1))
}

/* @Verif
requires 0 <= n
ensures (result == 0) if n == 0 else (0 <= result && result < n)
decreases n, 0
*/
m :: proc(n: int) -> int {
	if n == 0 do return 0
	return n - f(m(n - 1))
}
