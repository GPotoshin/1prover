package i_cant_believe_it_can_sort

import "core:fmt"

// odin run test/toccata/i_cant_believe_it_can_sort
main :: proc() {
	a := [?]int{3, 1, 4, 1, 5, 9, 2, 6}
	b := a
	i_cant_believe_it_can_sort(b[:])
	fmt.println(b)
	assert(b == [8]int{1, 1, 2, 3, 4, 5, 6, 9})

	empty: [0]int
	e := empty
	i_cant_believe_it_can_sort(e[:])
	assert(e == [0]int{})

	one := [?]int{7}
	o := one
	i_cant_believe_it_can_sort(o[:])
	assert(o == [1]int{7})

	reversed := [?]int{5, 4, 3, 2, 1}
	r := reversed
	i_cant_believe_it_can_sort(r[:])
	assert(r == [5]int{1, 2, 3, 4, 5})
}
