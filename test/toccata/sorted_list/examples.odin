package sorted_list

import "core:fmt"

// Find a number in a list that is in order, once by recursion and once with a loop. The run uses a
// list of five numbers and asks for every number around them.
// odin run test/toccata/sorted_list
main :: proc() {
	// the list with these values in this order, built from the last one back
	build :: proc(values: []int) -> ^List {
		list: ^List
		#reverse for v in values do list = new_clone(List{v, list})
		return list
	}

	list := build([]int{1, 3, 5, 7, 9})
	for x in 0 ..= 10 {
		is_there := x == 1 || x == 3 || x == 5 || x == 7 || x == 9
		assert(find(x, list) == is_there)
		assert(find_by_loop(x, list) == is_there)
	}
	fmt.println(find(7, list), find(4, list), find_by_loop(9, list), find_by_loop(0, list))
	assert(find(1, list) && find(9, list) && find_by_loop(1, list) && find_by_loop(9, list))
	assert(!find(0, list) && !find(10, list) && !find_by_loop(4, list) && !find_by_loop(8, list))

	// an empty list has nothing in it, and so does one that is looked past at both ends
	assert(!find(3, nil) && !find_by_loop(3, nil))
	one := new_clone(List{5, nil})
	assert(find(5, one) && find_by_loop(5, one))
	assert(!find(4, one) && !find(6, one) && !find_by_loop(4, one) && !find_by_loop(6, one))
}
