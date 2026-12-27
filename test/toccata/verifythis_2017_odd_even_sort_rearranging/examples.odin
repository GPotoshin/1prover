package verifythis_2017_odd_even_sort_rearranging

import "core:fmt"
import "core:slice"

// odin run test/toccata/verifythis_2017_odd_even_sort_rearranging
main :: proc() {
	a := [?]int{5, 2, 8, 1, 9, 1, 7, 3, 4}
	b := a
	odd_even_sort(b[:])
	fmt.println(b)
	assert(slice.is_sorted(b[:]))
	assert(b == [9]int{1, 1, 2, 3, 4, 5, 7, 8, 9})

	assert(array_max(b[:]) == 9)

	// one swap, and the pair moves the larger value to the right
	c := [?]int{4, 1}
	my_swap(c[:], 0, 1, 4)
	assert(c == [2]int{1, 4})

	d := [?]int{3, 3, 3}
	odd_even_sort(d[:])
	assert(d == [3]int{3, 3, 3})
}
