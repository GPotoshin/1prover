package relabel

import "core:fmt"

// odin run test/toccata/relabel
//
//          *                 *                 *
//        /   \      ->     /   \      labels    2   3   4
//       *     *           2     3     (inorder) 5      6
//      / \            5    6
main :: proc() {
	// three leaves in the tree, so the labels are 1, 2 and 3
	l1 := &Tree(int){nil, nil, 5}
	l2 := &Tree(int){nil, nil, 6}
	l3 := &Tree(int){nil, nil, 7}
	inner := &Tree(int){l1, l2, 0}
	root := &Tree(int){inner, l3, 0}

	got, after := relabel(root, 0)
	fmt.println("labels", leaves_of(got), "counter next =", after)
	assert(leaves_of(got) == [8]int{1, 2, 3, 0, 0, 0, 0, 0})
	assert(after == 3)
	// same shape: two subtrees under the root, and each of them has two leaves below
	assert(got.left != nil && got.right != nil)
	assert(got.left.left != nil && got.left.right != nil)
	assert(got.right.left == nil && got.right.right == nil)
	// distinct: 1, 2 and 3
	assert(all_different(got))

	// the counter carries on where the first call left off, so the second tree gets 4, 5 and 6
	second, next := relabel(root, after)
	fmt.println("labels", leaves_of(second), "counter next =", next)
	assert(leaves_of(second) == [8]int{4, 5, 6, 0, 0, 0, 0, 0})
	assert(next == 6)

	// a single leaf takes one label
	one, a := relabel(l1, 0)
	assert(one.value == 1 && a == 1)
}

// leaves_of reads the leaves from left to right into a fixed array, so that == is available on it.
leaves_of :: proc(t: ^Tree(int)) -> [8]int {
	got: [8]int
	n := 0
	collect(t, &got, &n)
	return got
}

collect :: proc(t: ^Tree(int), out: ^[8]int, n: ^int) {
	if t == nil do return
	if t.left == nil && t.right == nil {
		out[n^] = t.value
		n^ += 1
		return
	}
	collect(t.left, out, n)
	collect(t.right, out, n)
}

all_different :: proc(t: ^Tree(int)) -> bool {
	seen := leaves_of(t)
	for i in 0 ..< 8 {
		if seen[i] == 0 do continue
		for j in i + 1 ..< 8 {
			if seen[j] == 0 do continue
			if seen[i] == seen[j] do return false
		}
	}
	return true
}
