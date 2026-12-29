package resizable_array

import "core:fmt"

// odin run test/toccata/resizable_array
main :: proc() {
	// test1 of the original: make 10 0, r[0] <- 17, resize 7
	r, data := make_rarray(10, 0)
	defer delete(data)
	assert(r.length == 10)
	set(r, data[:], 0, 17)
	resize_to(&r, &data, 7)
	assert(get(r, data[:], 0) == 17)
	assert(r.length == 7)

	// test2: two arrays of ten, append the second to the first
	r1, dst := make_rarray(10, 0)
	defer delete(dst)
	set(r1, dst[:], 0, 17)
	r2, src := make_rarray(10, 0)
	defer delete(src)
	set(r2, src[:], 0, 42)
	append_to(&r1, &dst, r2, src[:])
	assert(r1.length == 20)
	assert(get(r1, dst[:], 0) == 17)
	assert(get(r1, dst[:], 10) == 42)
	assert(get(r2, src[:], 0) == 42)

	// shrinking fills the room beyond the length with the dummy
	resize_to(&r1, &dst, 3)
	assert(r1.length == 3 && dst[3] == 0 && len(dst) == 20)
	resize_to(&r1, &dst, 5)
	assert(r1.length == 5 && dst[4] == 0)

	// growing past the room copies what was there
	few, cells := make_rarray(2, -1)
	defer delete(cells)
	set(few, cells[:], 0, 8)
	set(few, cells[:], 1, 9)
	resize_to(&few, &cells, 6)
	assert(few.length == 6 && cells[0] == 8 && cells[1] == 9 && cells[5] == -1)

	fmt.println(r1.length, len(dst), get(r1, dst[:], 0), few.length, cells)
}
