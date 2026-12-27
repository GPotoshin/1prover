package vstte10_search_list

import "core:fmt"

// odin run test/toccata/vstte10_search_list
main :: proc() {
	// a list 1 2 3 without a zero
	a := List{1, &List{2, &List{3, nil}}}
	assert(search_list(&a) == 3)
	assert(search_loop(&a) == 3)

	// and one with a zero in the middle: 1 0 3
	b := List{1, &List{0, &List{3, nil}}}
	assert(search_list(&b) == 1)
	assert(search_loop(&b) == 1)

	// a zero first: 0 5
	c := List{0, &List{5, nil}}
	assert(search_list(&c) == 0)
	assert(search_loop(&c) == 0)

	// 4 5 0
	d := List{4, &List{5, &List{0, nil}}}
	assert(search_list(&d) == 2)
	assert(search_loop(&d) == 2)

	// and the recursive search from a position other than the start
	assert(search(10, &d) == 12)

	// a list of zeroes only: the first one is at the start
	e: List
	assert(search_list(&e) == 0)
	assert(search_list(nil) == 0)

	fmt.println(search_list(&a), search_list(&b), search_list(&c), search_list(&d), search(10, &d))
}
