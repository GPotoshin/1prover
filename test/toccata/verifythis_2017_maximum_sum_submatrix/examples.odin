package verifythis_2017_maximum_sum_submatrix

import "core:fmt"

// The matrix is row-major, rows * cols elements.
kadane :: proc(a: []int) -> (best: int) {
	m, _, _ := maximum_subarray(a)
	return m
}

// odin run test/toccata/verifythis_2017_maximum_sum_submatrix
main :: proc() {
	// The 4x5 matrix of the Why3 gallery test, as a flat row-major slice.
	m := [?]int{
		1, 2, -1, -4, -20,
		-8, -3, 4, 2, 1,
		3, 8, 10, 1, 3,
		-4, -1, 1, 7, -6,
	}
	s, rlo, rhi, clo, chi := maximum_submatrix(m[:], 4, 5)
	fmt.println("top-left", rlo, clo, "bottom-right", rhi, chi, "sum", s)
	assert(s == 29)
	assert(rlo == 1 && rhi == 4 && clo == 1 && chi == 4)

	// Every single cell is at most the best one.
	for r in 0..<4 {
		for c in 0..<5 {
			cell, _, _ := maximum_subarray(m[r*5+c:r*5+c+1])
			assert(cell <= s)
		}
	}

	// An all-negative matrix gives the empty submatrix, sum 0.
	n := [?]int{-1, -2, -3, -4}
	z, zrlo, zrhi, zclo, zchi := maximum_submatrix(n[:], 2, 2)
	assert(z == 0 && zrlo == 0 && zrhi == 0 && zclo == 0 && zchi == 0)

	// Kadane on its own: [2, 1, -5, 4, 3] has 4 + 3 = 7 as its best range.
	assert(kadane([]int{2, 1, -5, 4, 3}) == 7)
	assert(kadane([]int{-1, -2}) == 0)
}
