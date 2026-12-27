package selection_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/selection_sort
main :: proc() {
	for a in ([][]int{
		{},
		{1},
		{2, 1},
		{7, 3, 1},
		{53, 91, 17, -5, 413, 42, 69, 6},
		{4, 4, 4, 1, 1, 4},
	}) {
		b := slice.clone(a)
		selection_sort(b)
		fmt.println(b)
		assert(len(b) == len(a))
		for i in 1 ..< len(b) do assert(b[i - 1] <= b[i])
		// it is a permutation: the sorted copies agree element by element
		expected := slice.clone(a)
		slice.sort(expected)
		assert(slice.equal(b, expected))
	}

	two := []int{0, 0, 0, 0, 0, 0, 0, 0}
	test2(two)
	assert(slice.is_sorted(two))
	assert(two[0] == -5 && two[1] == 6 && two[7] == 413)

	one := []int{0, 0, 0}
	test1(one)
	assert(one[0] == 1 && one[1] == 3 && one[2] == 7)

	a := []int{5, 2, 9, 1}
	selection_sort(a)
	fmt.println(two, one, a)
	assert(a[0] == 1 && a[3] == 9)
}
