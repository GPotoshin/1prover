package verifythis_2018_le_rouge_et_le_noir_1

import "core:fmt"

// odin run test/toccata/verifythis_2018_le_rouge_et_le_noir_1
main :: proc() {
	count := make([]int, 51)
	defer delete(count)
	tilings(count, 50)

	fmt.println(count[0], count[1], count[2], count[3], count[4], count[5])
	// The first values: 1, 1, 1, 2, 4, 7 (all black; red 3 B; B red 3; red 4 gives the fourth of length 4)
	assert(count[0] == 1 && count[1] == 1 && count[2] == 1 && count[3] == 2 && count[4] == 4)
	assert(count[5] == 7)
	// The property asked by the problem: the number for 50, and it only grows
	assert(count[50] > count[40])
	for i in 1..<51 {
		assert(count[i] >= count[i - 1])
	}
	fmt.println("count[50] =", count[50])
}
