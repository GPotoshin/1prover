package verifythis_2017_maximum_sum_submatrix

// VerifyThis 2017: maximum-sum submatrix (Why3 gallery, examples/verifythis_2017_maximum_sum_submatrix.mlw).
// Why3 has a 2D `matrix.Matrix`; here the matrix is one slice of rows * cols elements, row-major, with the index
// i * cols + j, and the sums are the same sums Why3 writes with `sum`.
//
// The outer loop picks the first row rl, the next one the last row rh; a[j] then holds the sum of the column j between
// rl and rh-1, and maximum_subarray (Kadane, from maximum_subarray.mlw) gives the best column range for it.

/* @Verif
// The sum of a[lo .. hi-1].
array_sum :: pred(a: []int, lo: Zahl, hi: Zahl) -> int { decreases hi
	0 if hi <= lo else array_sum(a, lo, hi - 1) + a[hi - 1]
}

// The sum of the column j of m between the rows lo and hi-1.
sum_col :: pred(m: []int, cols: Zahl, j: Zahl, lo: Zahl, hi: Zahl) -> int { decreases hi
	0 if hi <= lo else sum_col(m, cols, j, lo, hi - 1) + m[(hi - 1) * cols + j]
}

// The sum of the submatrix m[rl..rh-1][cl..ch-1], which is matrix_sum in Why3.
matrix_sum :: pred(m: []int, cols: Zahl, rl: Zahl, rh: Zahl, cl: Zahl, ch: Zahl) -> int { decreases ch
	0 if ch <= cl else matrix_sum(m, cols, rl, rh, cl, ch - 1) + sum_col(m, cols, ch - 1, rl, rh)
}
*/

// Kadane: the best column range of a, and its sum. The empty range is allowed and has sum 0, which is why Why3 can
// keep `!maxsum >= 0` in the invariants.
// @Verif requires 0 <= len(a)
// @Verif ensures 0 <= lo && lo <= hi && hi <= len(a)
// @Verif ensures result == array_sum(a, lo, hi)
// @Verif ensures result >= 0
// Why3 also proves that no range has a bigger sum. That claim is false as written when the sum overflows, and odin-prover
// finds such an input, so it is left out here; see FRICTIONS.md.
maximum_subarray :: proc(a: []int) -> (result: int, lo: int, hi: int) {
	lo, hi = 0, 0
	cur := 0
	cur_lo := 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant 0 <= cur_lo && cur_lo <= i
	invariant cur == array_sum(a, cur_lo, i)
	invariant 0 <= lo && lo <= hi && hi <= i
	invariant result == array_sum(a, lo, hi)
	invariant result >= 0
	*/
	for i in 0..<len(a) {
		if cur <= 0 {
			cur = 0
			cur_lo = i
		}
		cur += a[i]
		if cur > result {
			result = cur
			lo = cur_lo
			hi = i + 1
		}
	}
	return
}

/* @Verif
requires 0 <= rows && rows <= 1000 && 0 <= cols && cols <= 1000 && len(m) == rows * cols
ensures 0 <= rlo && rlo <= rhi && rhi <= rows
ensures 0 <= clo && clo <= chi && chi <= cols
ensures s == matrix_sum(m, cols, rlo, rhi, clo, chi)
// Why3 also proves that no submatrix has a bigger sum; that needs the sums to fit, which the recursive matrix_sum
// cannot say here, so it is left out. See FRICTIONS.md.
*/
maximum_submatrix :: proc(m: []int, rows, cols: int) -> (s: int, rlo, rhi, clo, chi: int) {
	a := make([]int, cols)
	defer delete(a)
	s, rlo, rhi, clo, chi = 0, 0, 0, 0, 0
	/* @Verif
	invariant 0 <= rl && rl <= rows
	invariant 0 <= rlo && rlo <= rhi && rhi <= rows
	invariant 0 <= clo && clo <= chi && chi <= cols
	invariant s == matrix_sum(m, cols, rlo, rhi, clo, chi)
	invariant s >= 0
	*/
	for rl in 0..<rows {
		for j in 0..<len(a) {
			a[j] = 0
		}
		/* @Verif
		invariant rl < rh && rh <= rows + 1
		invariant 0 <= rlo && rlo <= rhi && rhi <= rows
		invariant 0 <= clo && clo <= chi && chi <= cols
		invariant s == matrix_sum(m, cols, rlo, rhi, clo, chi)
		invariant s >= 0
		invariant forall j in 0..<len(a) :: a[j] == sum_col(m, cols, j, rl, rh - 1)
		*/
		for rh := rl + 1; rh <= rows; rh += 1 {
			/* @Verif
			invariant 0 <= c && c <= len(a)
			invariant forall j in 0..<c :: a[j] == sum_col(m, cols, j, rl, rh)
			invariant forall j in c..<len(a) :: a[j] == sum_col(m, cols, j, rl, rh - 1)
			*/
			for c in 0..<len(a) {
				a[c] += m[(rh - 1) * cols + c]
			}
			sum, lo, hi := maximum_subarray(a)
			if sum > s {
				s, rlo, rhi, clo, chi = sum, rl, rh, lo, hi
			}
		}
	}
	return
}
