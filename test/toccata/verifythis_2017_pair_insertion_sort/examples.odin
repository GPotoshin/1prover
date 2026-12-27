package verifythis_2017_pair_insertion_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/verifythis_2017_pair_insertion_sort
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 1, 7}
	b := a
	pair_insertion_sort(b[:])
	fmt.println(b)
	assert(slice.is_sorted(b[:]))
	assert(b == [7]int{1, 1, 2, 5, 7, 8, 9})

	// Even length, already sorted, and one element: no shift needed.
	c := [?]int{1, 2, 3, 4}
	pair_insertion_sort(c[:])
	assert(c == [4]int{1, 2, 3, 4})

	d := [?]int{1}
	pair_insertion_sort(d[:])
	assert(d == [1]int{1})

	e := [?]int{4, 3, 2, 1}
	pair_insertion_sort(e[:])
	assert(e == [4]int{1, 2, 3, 4})
}
