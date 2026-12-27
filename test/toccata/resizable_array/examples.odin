package resizable_array

import "core:fmt"

// odin run test/toccata/resizable_array
main :: proc() {
	// test1 of the original: make 10 0, r[0] <- 17, resize 7
	r := make_rarray(10, 0)
	assert(r.length == 10)
	set(&r, 0, 17)
	resize_to(&r, 7)
	assert(get(&r, 0) == 17)
	assert(r.length == 7)

	// test2: two arrays of ten, append the second to the first
	r1 := make_rarray(10, 0)
	set(&r1, 0, 17)
	r2 := make_rarray(10, 0)
	set(&r2, 0, 42)
	append_to(&r1, &r2)
	assert(r1.length == 20)
	assert(get(&r1, 0) == 17)
	assert(get(&r1, 10) == 42)
	assert(get(&r2, 0) == 42)

	// shrinking fills the room beyond the length with the dummy
	resize_to(&r1, 3)
	assert(r1.length == 3 && r1.data[3] == 0 && len(r1.data) == 20)
	resize_to(&r1, 5)
	assert(r1.length == 5 && r1.data[4] == 0)

	// growing past the room copies what was there
	few := make_rarray(2, -1)
	set(&few, 0, 8)
	set(&few, 1, 9)
	resize_to(&few, 6)
	assert(few.length == 6 && few.data[0] == 8 && few.data[1] == 9 && few.data[5] == -1)

	fmt.println(r1.length, len(r1.data), get(&r1, 0), few.length, few.data)
}
