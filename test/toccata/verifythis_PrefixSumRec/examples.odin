package verifythis_PrefixSumRec

import "core:fmt"

// odin run test/toccata/verifythis_PrefixSumRec
main :: proc() {
	// Why3's test_harness: 8 numbers, and the prefix sums it asserts.
	a := []int{3, 1, 7, 0, 4, 1, 6, 3}
	compute_sums(a)
	fmt.println("prefix sums of [3, 1, 7, 0, 4, 1, 6, 3]:", a)
	assert(a[0] == 0)
	assert(a[1] == 3)
	assert(a[2] == 4)
	assert(a[3] == 11)
	assert(a[4] == 11)
	assert(a[5] == 15)
	assert(a[6] == 16)
	assert(a[7] == 22)

	// The same for four numbers: 0, a0[0], a0[0]+a0[1], ...
	b := []int{1, 2, 3, 4}
	compute_sums(b)
	fmt.println("prefix sums of [1, 2, 3, 4]:", b)
	assert(b[0] == 0 && b[1] == 1 && b[2] == 3 && b[3] == 6)

	// Two numbers, the shortest array the contract allows.
	c := []int{5, 7}
	compute_sums(c)
	assert(c[0] == 0 && c[1] == 5)

	// Both endpoint values are representable during the two passes.
	signed := []int{min(int), max(int), 1, -1}
	compute_sums(signed)
	assert(signed[0] == 0 && signed[1] == min(int) && signed[2] == -1 && signed[3] == 0)

	// sums of all sizes that are powers of two, checked against a running sum.
	sizes := []int{2, 4, 8, 16, 32}
	for n in sizes {
		d := make([]int, n)
		defer delete(d)
		for i in 0..<n {
			d[i] = i % 7
		}
		compute_sums(d)
		running := 0
		for i in 0..<n {
			assert(d[i] == running, "each entry is the sum of everything before it")
			running += i % 7
		}
	}
	fmt.println("verifythis_PrefixSumRec: all assertions hold")
}
