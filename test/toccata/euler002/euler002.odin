package euler002

// Project Euler, problem 2 (Why3 gallery, examples/euler002.mlw): the sum of the even-valued Fibonacci numbers that
// do not exceed m.
//
// Before each step x and y are F(3n) and F(3n+3). The sum includes the
// even terms strictly before x. Stop before computing a term above m
// and add the last one or two terms directly.

/* @Verif
fib :: func(n: Zahl) -> Zahl { 0 if n <= 0 else 1 if n == 1 else fib(n - 1) + fib(n - 2) }

// The Fibonacci number at 3n: the even ones, and every third one is even
fib_even :: func(n: Zahl) -> Zahl { fib(3 * n) }

// fib_sum_even m n: the sum of the even Fibonacci numbers at most m among the first n of them (axioms SumZero, SumEvenLe,
// SumEvenGt and SumOdd of the Why3 file)
fib_sum_even :: func(m, n: Zahl) -> Zahl {
	decreases n
	0 if n <= 0 else fib_sum_even(m, n - 1) + (fib(n - 1) if fib(n - 1) <= m && fib(n - 1) % 2 == 0 else 0)
}

grows :: lemma(k, n: Zahl) {
	requires 0 <= k && k <= n
	decreases n - k
	ensures 0 <= fib(k) && fib(k) <= fib(n)
}

triple :: lemma(k: Zahl) {
	requires k >= 0
	assert fib(k + 2) == fib(k) + fib(k + 1)
	assert fib(k + 3) == fib(k + 1) + fib(k + 2)
	assert fib(k + 4) == fib(k + 2) + fib(k + 3)
	assert fib(k + 5) == fib(k + 3) + fib(k + 4)
	ensures fib(k + 6) == 4 * fib(Zahl(k) + 3) + fib(k)
}

parity :: lemma(n: Zahl) {
	requires n >= 0
	decreases n
	ensures fib(3*n) % 2 == 0 && fib(3*n + 1) % 2 == 1 && fib(3*n + 2) % 2 == 1
}

next_sum :: lemma(m, n: Zahl) {
	requires n >= 0 && fib(3*n) <= m
	use parity(n)
	ensures fib_sum_even(m, 3*n + 3) == fib_sum_even(m, 3*n) + fib(3*n)
}

initial :: lemma() {
	ensures fib(0) == 0 && fib(3) == 2
}

// F(90) is the last even Fibonacci number that fits in a signed 64-bit word.
limits :: lemma(n: Zahl) {
	requires n >= 0 && fib(3*n) <= max(int)
	use grows(93, 3*n)
	use grows(3*n, 90)
	assert fib(93) > max(int)
	assert 3 * fib(90) < 2 * Zahl(max(int))
	ensures n <= 30 && 3 * fib(3*n) < 2 * Zahl(max(int))
}

advance :: lemma(m, n, x, y, s: Zahl) {
	requires 0 <= n && x <= m && m <= max(int)
	requires x == fib_even(n) && y == fib_even(n+1) && s == fib_sum_even(m, 3*n)
	requires 0 <= x && 3*x < y && y <= 5*x+2 && 0 <= s && 2*s <= x
	use limits(n)
	use next_sum(m, n)
	use triple(3*n)
	ensures n <= 30 && 0 <= s+x && s+x <= max(int)
	ensures 4*y+x == fib_even(n+2) && s+x == fib_sum_even(m, 3*(n+1))
	ensures 2 * (s+x) <= y && 3*y < 4*y+x && 4*y+x <= 5*y+2
}

answer :: pred(m, s: Zahl) -> bool {
	exists k: Zahl :: s == fib_sum_even(m, k) && fib(k) > m
}

finish :: lemma(m, n, s: Zahl) {
	requires 0 <= n && s == fib_sum_even(m, 3*n) && fib_even(n) > m
	ensures answer(m, s)
}

last_terms :: lemma(m, n, x, y, s: Zahl) {
	requires 0 <= n && x <= m && m <= max(int) && m < 4*y+x
	requires x == fib_even(n) && y == fib_even(n+1) && s == fib_sum_even(m, 3*n)
	requires 0 <= x && 3*x < y && y <= 5*x+2 && 0 <= s && 2*s <= x
	use advance(m, n, x, y, s)
	use limits(n+1)
	use next_sum(m, n+1)
	use finish(m, n+1, s+x)
	use finish(m, n+2, s+x+y)
	ensures 0 <= s+x && s+x <= max(int)
	ensures y > m ==> answer(m, s+x)
	ensures y <= m ==> s+x+y <= max(int) && answer(m, s+x+y)
}

past_limit :: lemma(m, cut, k: Zahl) {
	requires cut > 0 && fib(cut - 1) <= m && m < fib(cut)
	requires fib(k) > m
	decreases k - cut
	use grows(k, cut - 1)
	use grows(cut, k - 1)
	ensures k >= cut && fib_sum_even(m, k) == fib_sum_even(m, cut)
}

example :: lemma(s: Zahl) {
	requires answer(4000000, s)
	assert fib(33) <= 4000000 && 4000000 < fib(34)
	use forall k: Zahl :: past_limit(4000000, 34, k)
	assert fib_sum_even(4000000, 34) == 4613732
	ensures s == 4613732
}
*/

// @Verif requires m >= 0
// @Verif ensures answer(m, result)
f :: proc(m: int) -> int {
	x, y := 0, 2
	sum := 0
	n := 0
	// @Verif use initial()
	/* @Verif
	invariant 0 <= n && n <= 31
	invariant x == fib_even(n) && y == fib_even(Zahl(n)+1)
	invariant sum == fib_sum_even(m, 3*Zahl(n))
	invariant 0 <= x && 3 * Zahl(x) < y && y <= 5 * Zahl(x) + 2
	invariant 0 <= sum && 2 * Zahl(sum) <= x
	invariant x <= m
	decreases Zahl(m) - x
	*/
	// Compare before multiplying. The next term can exceed max(int).
	for y <= (m - x) / 4 {
		// @Verif use advance(m, n, x, y, sum)
		// @Verif assert 4*Zahl(y)+x <= m
		sum += x
		x, y = y, 4*y + x
		n += 1
	}
	// @Verif use last_terms(m, n, x, y, sum)
	if y > m do return sum + x
	return sum + x + y
}

// The answer the Why3 program checks: f 4_000_000, which is 4613732.
// @Verif ensures result == 4613732
run :: proc() -> int {
	result := f(4_000_000)
	// @Verif use example(result)
	return result
}
