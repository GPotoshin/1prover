package queens_bv

import "core:fmt"

// odin run test/toccata/queens_bv
main :: proc() {
	// Bit-vector N-queens: count solutions for small boards
	at4 := make([]int, 4)
	c4 := queens(at4, 4)
	fmt.println("queens_bv(4) =", c4)
	assert(c4 == 2)

	at8 := make([]int, 8)
	c8 := queens(at8, 8)
	fmt.println("queens_bv(8) =", c8)
	assert(c8 == 92)

	at1 := make([]int, 1)
	assert(queens(at1, 1) == 1)

	at2 := make([]int, 2)
	assert(queens(at2, 2) == 0)

	at3 := make([]int, 3)
	assert(queens(at3, 3) == 0)

	// 10-queens: 724 solutions
	at10 := make([]int, 10)
	c10 := queens(at10, 10)
	fmt.println("queens_bv(10) =", c10)
	assert(c10 == 724)
}
