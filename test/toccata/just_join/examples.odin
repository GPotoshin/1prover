package just_join

import "core:fmt"

depth :: proc(t: ^Tree) -> int {
	if t == nil do return 0
	return 1 + max(depth(t.left), depth(t.right))
}

collect :: proc(t: ^Tree, out: ^[dynamic]int) {
	if t == nil do return
	collect(t.left, out)
	append(out, t.value)
	collect(t.right, out)
}

// odin run test/toccata/just_join
main :: proc() {
	t: ^Tree = nil
	for x in ([]int{50, 30, 70, 20, 40, 60, 80, 10, 25, 35}) {
		t = insert(x, t)
	}
	got := make([dynamic]int, context.temp_allocator)
	collect(t, &got)
	fmt.println("in order:", got)
	assert(len(got) == 10)
	for i in 1 ..< len(got) do assert(got[i - 1] < got[i])

	// an AVL tree of ten nodes is at most five deep, which is the point of the rotations
	assert(depth(t) <= 5)

	// splitting finds what is there and what is not
	l, found, r := split(t, 40)
	assert(found)
	left := make([dynamic]int, context.temp_allocator)
	right := make([dynamic]int, context.temp_allocator)
	collect(l, &left)
	collect(r, &right)
	assert(len(left) == 5 && len(right) == 4)
	for x in left do assert(x < 40)
	for x in right do assert(x > 40)

	// the same for a value that is not in the tree
	_, nope, _ := split(t, 41)
	assert(!nope)

	// delete removes exactly one value
	u := delete(40, t)
	after := make([dynamic]int, context.temp_allocator)
	collect(u, &after)
	assert(len(after) == 9)
	for x in after do assert(x != 40)

	// the biggest element of the tree
	r2, m := split_last(t)
	assert(m == 80)
	_ = r2
}
