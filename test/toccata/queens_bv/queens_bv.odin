package queens_bv

import "base:intrinsics"

// The N-queens problem with bit vectors (Why3 gallery, examples/queens_bv.mlw, module NQueensBits).
//
// A solution is an array 'at' where at[q] is the column of the queen of row q. The search keeps three masks: 'a' the
// columns no queen has taken, 'b' what the queens attack along one diagonal, 'c' along the other. One step: the lowest
// free column of (a & ~b & ~c) is the queen of this row, and the next calls get (b | d) shifted up and (c | d) shifted down.
// Why3 carries the sets in ghost fields of a record with an invariant; here the masks are the arguments themselves.

SIZE :: 32

/* @Verif
bit :: pred(x: u32, i: Zahl) -> bool { x >> i & 1 == 1 }

// how many of the first n bits are set
popcount :: pred(x: u32, n: Zahl) -> Zahl { decreases n  0 if n <= 0 else popcount(x, n - 1) + (1 if bit(x, n - 1) else 0) }

// The columns of the first k rows are different, and no two queens of them attack each other
partial_solution :: pred(at: []int, k: Zahl) -> bool {
	forall i in 0..<k :: 0 <= at[i] && at[i] < len(at) && forall j in 0..<i ::
		at[i] != at[j] && at[i] - at[j] != i - j && at[i] - at[j] != j - i
}

solution :: pred(at: []int) -> bool { partial_solution(at, len(at)) }

// a is the free columns: the column i is in a exactly when no queen of the first k rows takes it
free_columns :: pred(at: []int, k: Zahl, a: u32) -> bool {
	forall i in 0..<32 :: bit(a, i) == (i < len(at) && forall j in 0..<k :: at[j] != i)
}

// b and c are what the queens of the first k rows attack along the two diagonals
left_attacked :: pred(at: []int, k: Zahl, b: u32) -> bool {
	forall i in 0..<32 :: !bit(b, i) == (forall j in 0..<k :: i - at[j] != k - j)
}

right_attacked :: pred(at: []int, k: Zahl, c: u32) -> bool {
	forall i in 0..<32 :: !bit(c, i) == (forall j in 0..<k :: i - at[j] != j - k)
}
*/

// t: how many ways the rows from k on can be filled, given the three masks
/* @Verif
requires n == len(at) && n <= SIZE && n > 0 && 0 <= k && k <= len(at)
// k + cardinal a = n, the invariant Why3 puts on the record with the masks
requires popcount(a, SIZE) == len(at) - k
ensures result >= 0
decreases len(at) - k
*/
t :: proc(at: []int, a, b, c: u32, n, k: int) -> int {
	if a == 0 {
		// A queen in every row: one more solution
		return 1
	}
	e := a &~ b &~ c
	f := 0
	/* @Verif
	invariant f >= 0
	*/
	for e != 0 {
		d := e & (~e + 1)
		e &= ~d
		at[k] = int(intrinsics.count_trailing_zeros(d))
		f += t(at, a &~ d, (b | d) << 1, (c | d) >> 1, n, k + 1)
	}
	return f
}

// queens: the number of solutions on a board of n rows
/* @Verif
requires n <= SIZE && len(at) == n && n > 0
ensures result >= 0
ensures result <= 1 << 24
*/
queens :: proc(at: []int, n: int) -> int {
	below: u32 = (~u32(0)) >> u32(SIZE - n)
	return t(at, below, 0, 0, n, 0)
}
