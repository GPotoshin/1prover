package random_access_list

import "core:fmt"

// odin run test/toccata/random_access_list

// What `shaped` says: the level of a node is the one its level field names, a node at this level has a block of
// 2^level values, and a Zero has nothing of its own.
well_shaped :: proc(t: ^Node($T), level: int) -> bool {
	if t == nil do return true
	if t.level != level do return false
	if !well_shaped(t.rest, level + 1) do return false
	if t.kind == .Zero do return t.block == nil
	want := 1
	for _ in 0..<level do want *= 2
	return t.block != nil && leaves(t.block) == want
}

// What `content` says, from the left, as a list to look at
show :: proc(t: ^Node(int)) {
	fmt.print(" [")
	for i in 0..<size(t) do fmt.printf(" %d", value_at(i, t))
	fmt.print(" ]")
}

twice :: proc(x: int) -> int { return 2 * x }

main :: proc() {
	// The empty list, then 10 values in front of it one at a time: 10 is 1010 in binary, so 4 levels
	list: ^Node(int)
	assert(size(list) == 0 && list == nil)
	for i in 1..=10 do list = cons(i, list)
	assert(size(list) == 10 && well_shaped(list, 0))
	for i in 0..<10 do assert(value_at(i, list) == 10 - i)
	fmt.print("10 consed values:")
	show(list)
	fmt.println()

	// One value replaced: 8 is at position 2
	list2 := update_value(2, 99, list)
	assert(size(list2) == 10 && well_shaped(list2, 0))
	assert(value_at(2, list2) == 99)
	for i in 0..<10 do if i != 2 do assert(value_at(i, list2) == value_at(i, list))
	assert(value_at(2, list) == 8) // the old list is still what it was
	fmt.print("with 99 in place of 8:")
	show(list2)
	fmt.println()

	// The first value gone
	rest := tail(list)
	assert(size(rest) == 9 && well_shaped(rest, 0))
	assert(value_at(0, rest) == 9 && value_at(8, rest) == 1)
	fmt.print("without the first value:")
	show(rest)
	fmt.println()

	// And a procedure applied to one value, at every place there is
	for i in 0..<10 {
		doubled := fupdate(twice, i, list)
		assert(size(doubled) == 10 && well_shaped(doubled, 0))
		assert(value_at(i, doubled) == 2 * value_at(i, list))
		for j in 0..<10 do if j != i do assert(value_at(j, doubled) == value_at(j, list))
	}
	doubled := fupdate(twice, 6, list)
	fmt.print("with the value at 6 doubled:")
	show(doubled)
	fmt.println()

	// Deeper: 40 values is 6 levels, and 37 is at position 37
	many: ^Node(int)
	for i in 0..<40 do many = cons(i, many)
	assert(size(many) == 40 && well_shaped(many, 0))
	assert(value_at(37, many) == 2)
	assert(value_at(0, many) == 39)
	one_at := fupdate(twice, 37, many)
	assert(value_at(37, one_at) == 4 && size(one_at) == 40)
	fmt.println("random_access_list: all assertions hold")
}
