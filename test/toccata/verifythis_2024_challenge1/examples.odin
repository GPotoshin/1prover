package verifythis_2024_challenge1

import "core:fmt"

// odin run test/toccata/verifythis_2024_challenge1
main :: proc() {
	// n = 12 = 3 * (2 * 2) + 0: three chunks of four, each cut into two subsegments of two.
	src := []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12}
	dst := make([]int, len(src))
	defer delete(dst)
	smart_array_copy_0b(12, 2, 2, 3, 0, src, dst)
	for i in 0..<len(src) {
		assert(dst[i] == src[i], "every element arrives")
	}
	fmt.println("12 = 3 * (2 * 2) + 0:", dst)

	// A remainder: n = 11 = 2 * (2 * 2) + 3, the last three elements are copied where they are.
	src2 := []int{1, 1, 2, 2, 3, 3, 4, 5, 6, 7, 8}
	dst2 := make([]int, len(src2))
	defer delete(dst2)
	smart_array_copy_0b(11, 2, 2, 2, 3, src2, dst2)
	for i in 0..<len(src2) {
		assert(dst2[i] == src2[i])
	}
	fmt.println("11 = 2 * (2 * 2) + 3:", dst2)

	// One chunk of three subsegments of two, with no remainder, and a single-element block.
	src3 := []int{9, 8, 7, 6, 5, 4}
	dst3 := make([]int, len(src3))
	defer delete(dst3)
	smart_array_copy_0(6, 2, 3, 1, 0, src3, dst3)
	for i in 0..<len(src3) {
		assert(dst3[i] == src3[i])
	}
	fmt.println("6 = 1 * (2 * 3) + 0:", dst3)

	// identity and permute are what the contract says.
	p := make([]int, 4)
	defer delete(p)
	invp := make([]int, 4)
	defer delete(invp)
	permute(p, invp, 4)
	for i in 0..<4 {
		assert(p[invp[i]] == i && invp[p[i]] == i)
	}
	id := identity(4)
	defer delete(id)
	assert(id[3] == 3)
	fmt.println("permute:", p, "inverse:", invp)
	fmt.println("verifythis_2024_challenge1: all assertions hold")
}
