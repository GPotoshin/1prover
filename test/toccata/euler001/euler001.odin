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

bounded_sum :: lemma(i, n: Zahl) {
	requires 0 <= i && i <= n
	decreases n - i
	ensures sum_multiple_3_5_lt(i) <= sum_multiple_3_5_lt(n)
}

square :: pred(n: Zahl) -> Zahl { n * n }

// tr n, the n-th triangular number
tr :: pred(n: Zahl) -> Zahl { n * (n + 1) / 2 }

// closed_formula_aux and closed_formula of the Why3 file
closed_formula :: pred(n: Zahl) -> Zahl { 3 * tr((n - 1) / 3) + 5 * tr((n - 1) / 5) - 15 * tr((n - 1) / 15) }

// The step the induction needs, for the case where n is not a multiple of 3 or 5
step_no_multiple :: lemma(n: Zahl) {
	requires n > 0 && (n - 1) % 3 != 0 && (n - 1) % 5 != 0
	ensures sum_multiple_3_5_lt(n) == sum_multiple_3_5_lt(n - 1)
}

twice :: pred(q: Zahl) -> Zahl { q * (q + 1) }

increase :: lemma(q: Zahl) {
	requires 0 <= q
	ensures twice(q + 1) == twice(q) + 2 * (q + 1)
}

step3 :: lemma(j: Zahl) {
	requires j > 0
	use increase((j - 1) / 3)
	ensures 3 * twice(j / 3) == 3 * twice((j - 1) / 3) + (2 * j if j % 3 == 0 else 0)
}

step5 :: lemma(j: Zahl) {
	requires j > 0
	use increase((j - 1) / 5)
	ensures 5 * twice(j / 5) == 5 * twice((j - 1) / 5) + (2 * j if j % 5 == 0 else 0)
}

step15 :: lemma(j: Zahl) {
	requires j > 0
	use increase((j - 1) / 15)
	ensures 15 * twice(j / 15) == 15 * twice((j - 1) / 15) + (2 * j if j % 15 == 0 else 0)
}

total :: pred(j: Zahl) -> Zahl { 3 * twice(j / 3) + 5 * twice(j / 5) - 15 * twice(j / 15) }

// Count a multiple of fifteen once, even though both progressions contain it.
next_total :: lemma(j: Zahl) {
	requires j > 0
	use step3(j)
	use step5(j)
	use step15(j)
	assert (j % 15 == 0) == (j % 3 == 0 && j % 5 == 0)
	ensures total(j) == total(j - 1) + (2 * j if j % 3 == 0 || j % 5 == 0 else 0)
}

closed_sum :: lemma(n: Zahl) {
	requires n >= 1
	decreases n
	use next_total(n - 1)
	assert n > 1 ==> 2 * sum_multiple_3_5_lt(n - 1) == total(n - 2)
	ensures 2 * sum_multiple_3_5_lt(n) == total(n - 1)
}

multiples_bound :: lemma(n, p, q: Zahl) {
	requires n >= 1 && p >= 3 && q >= 0 && p * q < n
	ensures 0 <= p * twice(q) && p * twice(q) * 2 <= square(n)
}
*/

// The program of module Euler001: the closed formula, with three divisions by 3, 5 and 15.
// @Verif requires n >= 1 && square(n) <= max(int)
// @Verif ensures result == sum_multiple_3_5_lt(n)
solve :: proc(n: int) -> int {
	n3 := (n - 1) / 3
	n5 := (n - 1) / 5
	n15 := (n - 1) / 15
	// @Verif use closed_sum(n)
	// @Verif use multiples_bound(n, 3, n3)
	// @Verif use multiples_bound(n, 5, n5)
	// @Verif use multiples_bound(n, 15, n15)
	return (3 * n3 * (n3 + 1) + 5 * n5 * (n5 + 1) - 15 * n15 * (n15 + 1)) / 2
}

// The same number added one at a time, the way the induction in the Why3 file goes.
// Each term is nonnegative, so a representable final sum bounds every prefix.
// @Verif requires n >= 0 && sum_multiple_3_5_lt(n) <= max(int)
// @Verif ensures result == sum_multiple_3_5_lt(n)
by_loop :: proc(n: int) -> int {
	sum := 0
	/* @Verif
	invariant sum == sum_multiple_3_5_lt(i)
	invariant sum >= 0
	*/
	for i in 0..<n {
		// @Verif use bounded_sum(i + 1, n)
		if i % 3 == 0 || i % 5 == 0 {
			sum += i
		}
	}
	return sum
}
