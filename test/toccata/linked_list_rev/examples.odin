package linked_list_rev

import "core:fmt"

// odin run test/toccata/linked_list_rev
//
// A location is an index and null is -1, as in the port: next[p] is the follower of p, and values[p] is what the node
// holds. The list 0 -> 1 -> 2 -> 3 is the one reversed first, then the two lists of the original's app are joined.
main :: proc() {
	values := [?]int{1, 2, 3, 4}
	next := [?]int{1, 2, 3, -1}
	head := in_place_reverse(next[:], 0)
	assert(head == 3)
	out: [4]int
	assert(walk(next[:], head, values[:], out[:]) == 4)
	fmt.println(out)
	assert(out == [4]int{4, 3, 2, 1})

	// The empty list comes back empty, and a single node stays where it is.
	empty: [1]int
	assert(in_place_reverse(empty[:], -1) == -1)
	one := [?]int{-1}
	assert(in_place_reverse(one[:], 0) == 0)

	// Reverse a noncontiguous chain and preserve unrelated links.
	sparse := [?]int{4, 3, 0, -1, 1}
	assert(in_place_reverse(sparse[:], 4) == 3)
	assert(sparse == [5]int{4, 4, 0, 1, -1})
	assert(app(sparse[:], -1, 3) == 3)
	assert(app(sparse[:], 3, -1) == 3)

	// app: two lists one after the other, then the whole thing reversed.
	two := [?]int{1, 2, -1, 4, 5, -1}
	joined := app(two[:], 0, 3)
	assert(joined == 0)
	vals := [?]int{10, 20, 30, 40, 50, 60}
	joined_out: [6]int
	assert(walk(two[:], joined, vals[:], joined_out[:]) == 6)
	assert(joined_out == [6]int{10, 20, 30, 40, 50, 60})
	back := in_place_reverse(two[:], joined)
	back_out: [6]int
	assert(walk(two[:], back, vals[:], back_out[:]) == 6)
	fmt.println(back_out)
	assert(back_out == [6]int{60, 50, 40, 30, 20, 10})
}

// The values along the list from head, in order; it returns how many there are.
walk :: proc(next: []int, head: int, values: []int, out: []int) -> int {
	i := 0
	p := head
	for p != -1 {
		out[i] = values[p]
		i += 1
		p = next[p]
	}
	return i
}
