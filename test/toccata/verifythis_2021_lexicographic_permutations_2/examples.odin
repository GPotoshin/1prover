package verifythis_2021_lexicographic_permutations_2

import "core:fmt"

// odin run test/toccata/verifythis_2021_lexicographic_permutations_2
main :: proc() {
	// The sequence of 1, 2, 3 in lexicographic order, one step at a time.
	a := []int{1, 2, 3}
	seen := 1
	for next(a) {
		seen += 1
		fmt.println(" ", a)
	}
	assert(seen == 6, "three different values have 3! = 6 permutations")
	assert(a[0] == 3 && a[1] == 2 && a[2] == 1, "the last one is the descending one")

	// Duplicates are not permutations of each other: [1, 1, 2] has three of them.
	b := []int{1, 1, 2}
	steps := 0
	for c := 0; c < 10; c += 1 {
		if !next(b) {
			break
		}
		steps += 1
	}
	assert(steps == 2, "[1, 1, 2], [1, 2, 1], [2, 1, 1]")
	assert(b[0] == 2 && b[1] == 1 && b[2] == 1)

	// A single element and an empty one have no next permutation.
	one := []int{7}
	assert(!next(one), "one element is already the last")
	assert(one[0] == 7, "and it does not move")
	empty: []int
	assert(!next(empty))

	// The source's own start: the four permutations of 0, 1 have 2! - 1 = 1 step.
	d := []int{0, 1}
	assert(next(d) && d[0] == 1 && d[1] == 0)
	assert(!next(d))
	fmt.println("count_next of [1, 2, 3, 4] within 30:", count_next([]int{1, 2, 3, 4}, 30), "steps after the first")
	fmt.println("verifythis_2021_lexicographic_permutations_2: all assertions hold")
}
