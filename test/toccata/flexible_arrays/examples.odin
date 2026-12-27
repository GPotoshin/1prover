package flexible_arrays

import "core:fmt"
import "core:slice"

// An array that grows and shrinks at both ends, kept as a Braun tree: element 0 is at the top, the
// odd places are on the left and the others on the right. Nothing is ever changed in place, so the
// array that an operation was given is still there afterwards.
// odin run test/toccata/flexible_arrays
main :: proc() {
	// the tree as what it stands for, which is what get says
	read :: proc(t: ^Tree(int), n: int) -> []int {
		result := make([]int, n)
		for i in 0 ..< n do result[i] = get(t, i)
		return result
	}
	// the array with these elements in this order, built by setting them one at a time
	from_values :: proc(values: []int) -> ^Tree(int) {
		base, _ := make_both(len(values) - 1, 0)
		t := base
		for v, i in values do t = set(t, i, v)
		return t
	}

	a := from_values([]int{10, 20, 30, 40})
	fmt.println(read(a, 4))
	assert(slice.equal(read(a, 4), []int{10, 20, 30, 40}))

	// make_both gives one array with n + 1 elements and one with n, both of them all v
	long, short := make_both(4, 7)
	assert(slice.equal(read(long, 5), []int{7, 7, 7, 7, 7}))
	assert(slice.equal(read(short, 4), []int{7, 7, 7, 7}))

	// in and out at both ends
	front := push_front(0, a)
	back := push_back(a, 4, 50)
	fmt.println(read(front, 5), read(back, 5))
	assert(slice.equal(read(front, 5), []int{0, 10, 20, 30, 40}))
	assert(slice.equal(read(back, 5), []int{10, 20, 30, 40, 50}))
	assert(slice.equal(read(pop_front(front), 4), []int{10, 20, 30, 40}))
	assert(slice.equal(read(pop_back(back, 5), 4), []int{10, 20, 30, 40}))
	assert(read(pop_front(pop_front(a)), 2)[0] == 30)

	// set gives a new array, and the one it was given is unchanged
	changed := set(a, 1, 99)
	fmt.println(read(changed, 4), read(a, 4))
	assert(slice.equal(read(changed, 4), []int{10, 99, 30, 40}))
	assert(slice.equal(read(a, 4), []int{10, 20, 30, 40}))

	// an array of one is emptied from either end
	single, _ := make_both(0, 5)
	assert(get(single, 0) == 5 && pop_front(single) == nil && pop_back(single, 1) == nil)
}
