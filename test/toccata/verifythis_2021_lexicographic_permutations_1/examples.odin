package verifythis_2021_lexicographic_permutations_1

import "core:fmt"

// odin run test/toccata/verifythis_2021_lexicographic_permutations_1
main :: proc() {
	// the six permutations of 123, in lexicographic order
	a := [?]int{2, 3, 1}
	b := a
	out := make([]int, 6 * 3)
	defer delete(out)
	count := permut(b[:], out, 6)
	fmt.println("count", count)
	assert(count == 6)
	want := [?]int{1, 2, 3, 1, 3, 2, 2, 1, 3, 2, 3, 1, 3, 1, 2, 3, 2, 1}
	for i in 0..<18 {
		assert(out[i] == want[i])
	}

	// next on the last permutation says there is none, and it does not change the array
	c := [?]int{3, 2, 1}
	assert(!next(c[:]))
	assert(c == [3]int{3, 2, 1})

	// and on 1 2 3 it gives 1 3 2
	d := [?]int{1, 2, 3}
	assert(next(d[:]))
	assert(d == [3]int{1, 3, 2})

	// sort, which the original only specifies
	e := [?]int{4, 1, 3, 1, 2}
	sort(e[:])
	assert(e == [5]int{1, 1, 2, 3, 4})
}
