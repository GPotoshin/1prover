package binary_search

import "core:fmt"

// odin run test/toccata/binary_search
main :: proc() {
	a := []int{1, 3, 3, 3, 8, 13}
	for x in 0..=14 {
		at, found := search(a, x)
		near, found_near := search_anywhere(a, x)
		last, found_last := search_last(a, x)
		fast, found_fast := search_fast(a, x)
		is_there := x == 1 || x == 3 || x == 8 || x == 13
		assert(found == is_there && found_near == is_there && found_last == is_there && found_fast == is_there)
		if is_there do assert(a[at] == x && a[near] == x && a[last] == x && a[fast] == x)
	}
	last, _ := search_last(a, 3)
	at, found := search_32([]i32{-5, 0, 7}, 7)
	row, column, is_there := search_table([]int{1, 4, 9, 2, 5, 12}, 2, 3, 5)
	fmt.println(last, at, found, first_true([]bool{false, false, true}), row, column, is_there)
	assert(last == 3 && at == 2 && found && row == 1 && column == 1 && is_there)
}
