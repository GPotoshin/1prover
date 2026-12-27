package verifythis_2016_matrix_multiplication

import "core:fmt"

// odin run test/toccata/verifythis_2016_matrix_multiplication
// Matrices are flat, row by row: 2x2
//     A = [1 2; 3 4]   B = [5 6; 7 8]   A*B = [19 22; 43 50]
main :: proc() {
	a := [?]int{1, 2, 3, 4}
	b := [?]int{5, 6, 7, 8}
	c := [?]int{0, 0, 0, 0}
	matrix_multiply(a[:], b[:], c[:], 2)
	fmt.println("A*B =", c)
	assert(c == [4]int{19, 22, 43, 50})

	// the 1x1 case, and the identity
	one_a := [?]int{7}
	one_b := [?]int{6}
	one_c := [?]int{0}
	matrix_multiply(one_a[:], one_b[:], one_c[:], 1)
	assert(one_c == [1]int{42})

	id := [?]int{1, 0, 0, 1}
	d := [?]int{0, 0, 0, 0}
	m := [?]int{9, 8, 7, 6}
	matrix_multiply(id[:], m[:], d[:], 2)
	assert(d == m)

	// A * I = A as well, which is what makes this a product at all
	e := [?]int{0, 0, 0, 0}
	matrix_multiply(m[:], id[:], e[:], 2)
	assert(e == m)
}
