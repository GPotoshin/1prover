package tree_of_array

import "core:fmt"

// odin run test/toccata/tree_of_array
// Seven elements go in the middle first: a[3] = 4 is the root, then 2 and 6, then 1 3 5 7. The inorder walk gives the
// array back, which is the original's `inorder result = to_list a 0 (length a)`.
main :: proc() {
	a := [?]int{1, 2, 3, 4, 5, 6, 7}
	want := [?]int{1, 2, 3, 4, 5, 6, 7, 0}
	t := tree_of_array(a[:])
	fmt.println("root", t.value, "inorder", inorder(t))
	assert(t.value == 4)
	assert(t.left.value == 2 && t.right.value == 6)
	assert(inorder(t) == want)
	assert(size(t) == 7 && height(t) == 3)
	assert(power(height(t) - 1) <= size(t) && size(t) < power(height(t)))

	// an empty array gives nil, and the second clause of the original is vacuous there
	empty := [?]int{}
	assert(tree_of_array(empty[:]) == nil)

	// one element: a tree of size 1 and height 1, and 2^0 <= 1 < 2^1
	one := [?]int{42}
	u := tree_of_array(one[:])
	assert(u.value == 42 && size(u) == 1 && height(u) == 1)
}

size :: proc(t: ^Tree(int)) -> int {
	if t == nil do return 0
	return size(t.left) + 1 + size(t.right)
}

height :: proc(t: ^Tree(int)) -> int {
	if t == nil do return 0
	return 1 + max(height(t.left), height(t.right))
}

power :: proc(n: int) -> int {
	if n <= 0 do return 1
	return 2 * power(n - 1)
}

// inorder writes the walk into a fixed array and returns it, so that == is available on it.
inorder :: proc(t: ^Tree(int)) -> [8]int {
	got: [8]int
	n := 0
	walk(t, &got, &n)
	return got
}

walk :: proc(t: ^Tree(int), out: ^[8]int, n: ^int) {
	if t == nil do return
	walk(t.left, out, n)
	out[n^] = t.value
	n^ += 1
	walk(t.right, out, n)
}
