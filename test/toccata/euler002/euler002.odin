package euler002

// Project Euler, problem 2 (Why3 gallery, examples/euler002.mlw): the sum of the even-valued Fibonacci numbers that
// do not exceed m.
//
// Why3 keeps three numbers (the Fibonacci numbers at k and k+3, and the sum) and two ghost indices, and every term of
// the sequence x = 0, 2, 8, 34, ... is x[n] = fib(3n). The invariants say exactly that, so the loop ends with a prefix of
// the sum and a Fibonacci number over m.

/* @Verif
fib :: pred(n: Zahl) -> Zahl { 0 if n <= 0 else 1 if n == 1 else fib(n - 1) + fib(n - 2) }

// The Fibonacci number at 3n: the even ones, and every third one is even
fib_even :: pred(n: Zahl) -> Zahl { fib(3 * n) }

// fib_sum_even m n: the sum of the even Fibonacci numbers below m among the first n of them (axioms SumZero, SumEvenLe,
// SumEvenGt and SumOdd of the Why3 file)
fib_sum_even :: pred(m, n: Zahl) -> Zahl {
	decreases n
	0 if n <= 0 else fib_sum_even(m, n - 1) + (fib(n - 1) if fib(n - 1) <= m && fib(n - 1) % 2 == 0 else 0)
}
*/

// @Verif requires m >= 0
// @Verif ensures exists n: Zahl :: result == fib_sum_even(m, n) && fib(n) > m
f :: proc(m: int) -> int {
	x, y := 0, 2
	sum := 0
	n, k := 0, 0
	/* @Verif
	invariant x == fib_even(n)
	invariant x == fib(k)
	invariant y == fib_even(n + 1)
	invariant y == fib(k + 3)
	invariant sum == fib_sum_even(m, k)
	invariant 0 <= x && x <= y
	decreases m - x
	*/
	for x <= m {
		tmp := x
		x = y
		y = 4 * y + tmp
		sum += tmp
		n += 1
		k += 3
	}
	return sum
}

// The answer the Why3 program checks: f 4_000_000, which is 4613732.
// @Verif ensures result == 4613732
run :: proc() -> int { return f(4_000_000) }
