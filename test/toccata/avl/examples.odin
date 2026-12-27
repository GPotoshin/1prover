package avl

import "core:fmt"

// The nodes are never given back, as in a language with a garbage collector, so this is only for a small program or an arena.
main :: proc() {
	less :: proc(a, b: int) -> bool { return a < b }
	print :: proc(name: string, t: ^Node(int)) {
		fmt.printf("%s (%d values, height %d):", name, count(t), height(t))
		for i in 0..<count(t) do fmt.printf(" %d", value_at(t, i))
		fmt.println()
	}
	is_well_made :: proc(t: ^Node(int)) -> bool {
		if t == nil do return true
		return is_well_made(t.left) && is_well_made(t.right) && abs(height(t.left) - height(t.right)) <= BALANCE &&
			t.height == 1 + max(height(t.left), height(t.right)) && t.count == 1 + count(t.left) + count(t.right)
	}

	tree: ^Node(int)
	for i in 0..<1000 do tree = insert(tree, i * 379 % 1000, less)
	assert(count(tree) == 1000 && height(tree) <= 14 && is_well_made(tree))
	for i in 0..<1000 do assert(value_at(tree, i) == i)

	old := tree
	for i in 0..<1000 do if i % 100 != 0 do tree = remove(tree, i, less)
	print("without most of them", tree)
	assert(count(old) == 1000 && is_well_made(tree))

	before, after := split(tree, 450, less)
	print("before 450", before)
	print("after 450", after)
	print("the other way around", concat(after, before))

	first, second := split_at(old, 10)
	assert(count(first) == 10 && count(second) == 990 && is_well_made(first) && is_well_made(second))
	assert(is_well_made(join(first, -1, second)) && is_well_made(add_last(add_first(-1, second), -1)))
	rest, last := take_last(tree)
	print("without the last one", rest)
	assert(last == 900)
	if value, found := find(tree, 300, less); found do fmt.println("found", value)
}
