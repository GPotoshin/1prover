package verifythis_2019_ghc_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/verifythis_2019_ghc_sort
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 1, 7, 3, 4, 6}
	b := a
	ghc_sort(b[:])
	fmt.println(b)
	assert(slice.is_sorted(b[:]))
	assert(b == [10]int{1, 1, 2, 3, 4, 5, 6, 7, 8, 9})

	// the cutpoints of a sawtooth: every turn is a cut
	s := [?]int{1, 2, 3, 2, 1, 5, 4}
	cut := make([]int, 8)
	defer delete(cut)
	count := cutpoints(s[:], cut)
	fmt.println("cutpoints", cut[:count])
	assert(count >= 2 && cut[0] == 0 && cut[count - 1] == 7)

	// already sorted, one element, and backwards
	c := [?]int{1, 2, 3, 4, 5}
	ghc_sort(c[:])
	assert(c == [5]int{1, 2, 3, 4, 5})

	d := [?]int{1}
	ghc_sort(d[:])
	assert(d == [1]int{1})

	e := [?]int{5, 4, 3, 2, 1}
	ghc_sort(e[:])
	assert(e == [5]int{1, 2, 3, 4, 5})
}
