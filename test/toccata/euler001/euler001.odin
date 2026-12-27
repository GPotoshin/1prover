package euler001

// Project Euler, problem 1 (Why3 gallery, examples/euler001.mlw): the sum of all the multiples of 3 or 5 below n.
//
// The Why3 file proves the closed formula by induction on n, from the axioms SumEmpty, SumNo and SumYes of
// 'sum_multiple_3_5_lt' and the triangular numbers. Here that function is the recursion those axioms describe, and the
// closed formula is written with 'tr' as in the theory TriangularNumbers.

/* @Verif
// The sum of the multiples of 3 or 5 below n: SumEmpty, SumNo and SumYes, in one recursion.
sum_multiple_3_5_lt :: pred(n: Zahl) -> Zahl {
	decreases n
	0 if n <= 0 else sum_multiple_3_5_lt(n - 1) + (n - 1 if ((n - 1) % 3 == 0 || (n - 1) % 5 == 0) else 0)
}

// tr n, the n-th triangular number
tr :: pred(n: Zahl) -> Zahl { n * (n + 1) / 2 }

// closed_formula_aux and closed_formula of the Why3 file
closed_formula :: pred(n: Zahl) -> Zahl { 3 * tr((n - 1) / 3) + 5 * tr((n - 1) / 5) - 15 * tr((n - 1) / 15) }

// The step the induction needs, for the case where n is not a multiple of 3 or 5
step_no_multiple :: lemma(n: Zahl) {
	requires n > 0 && (n - 1) % 3 != 0 && (n - 1) % 5 != 0
	ensures sum_multiple_3_5_lt(n) == sum_multiple_3_5_lt(n - 1)
}
*/

// The program of module Euler001: the closed formula, with three divisions by 3, 5 and 15.
// @Verif requires n >= 1 && n * n <= max(int)
// @Verif ensures result == sum_multiple_3_5_lt(n)
solve :: proc(n: int) -> int {
	n3 := (n - 1) / 3
	n5 := (n - 1) / 5
	n15 := (n - 1) / 15
	return (3 * n3 * (n3 + 1) + 5 * n5 * (n5 + 1) - 15 * n15 * (n15 + 1)) / 2
}

// The same number added one at a time, the way the induction in the Why3 file goes.
// @Verif requires n >= 0
// @Verif ensures result == sum_multiple_3_5_lt(n)
by_loop :: proc(n: int) -> int {
	sum := 0
	/* @Verif
	invariant sum == sum_multiple_3_5_lt(i)
	invariant sum >= 0
	*/
	for i in 0..<n {
		if i % 3 == 0 || i % 5 == 0 {
			sum += i
		}
	}
	return sum
}
