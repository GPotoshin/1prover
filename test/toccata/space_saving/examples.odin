package space_saving

import "core:fmt"

// odin run test/toccata/space_saving
main :: proc() {
	// 7 values, 2 counters: 1 shows up four times, so it is one of them
	s := []int{1, 2, 1, 1, 3, 1, 2}
	e, c := space_saving(s, 2)
	fmt.println(e, c)
	found := false
	for x in e do if x == 1 do found = true
	assert(found)
	assert(len(e) == 2 && len(c) == 2)
	total := 0
	for x in c do total += x
	assert(total == len(s))

	// every value of a two-value stream that is in it more than n/2 times is among the counters
	t := []int{5, 5, 3, 5, 3, 5}
	e2, c2 := space_saving(t, 2)
	fmt.println(e2, c2)
	found = false
	for x in e2 do if x == 5 do found = true
	assert(found)

	// the helpers on their own
	assert(minimum([]int{3, 1, 2}) == 1)
	assert(minimum([]int{4}) == 0)
	assert(find(3, 9, []int{1, 9, 4}) == 1)
	assert(find(3, 7, []int{1, 9, 4}) == 3)
	cs := []int{0, 0, 0}
	increment(cs, 2)
	assert(cs[2] == 1 && cs[0] == 0)

	// a stream with a single value and two counters
	e3, c3 := space_saving([]int{8, 8, 8}, 2)
	fmt.println(e3, c3)
	assert(c3[0] + c3[1] == 3)
}
