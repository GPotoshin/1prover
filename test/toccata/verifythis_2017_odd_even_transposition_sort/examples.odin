package verifythis_2017_odd_even_transposition_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/verifythis_2017_odd_even_transposition_sort
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 1, 7, 3}
	b := a
	odd_even_transposition_sort(b[:])
	fmt.println(b)
	assert(slice.is_sorted(b[:]))
	assert(b == [8]int{1, 1, 2, 3, 5, 7, 8, 9})

	c := [?]int{1, 2, 3, 4, 5}
	odd_even_transposition_sort(c[:])
	assert(c == [5]int{1, 2, 3, 4, 5})

	d := [?]int{2, 1}
	odd_even_transposition_sort(d[:])
	assert(d == [2]int{1, 2})
}
