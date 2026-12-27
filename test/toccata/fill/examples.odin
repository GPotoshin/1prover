package fill

import "core:fmt"

// odin run test/toccata/fill
//
//          4
//        /   \
//       2     6
//      / \   / \
//     1   3 5   7
// inorder is 1 2 3 4 5 6 7, so a full pass writes 1 2 3 4 5 6 7 and returns 7.
main :: proc() {
	n7 := &Tree(int){nil, 7, nil}
	n6 := &Tree(int){nil, 6, nil}
	n5 := &Tree(int){nil, 5, nil}
	n3 := &Tree(int){nil, 3, nil}
	n1 := &Tree(int){nil, 1, nil}
	n2 := &Tree(int){n1, 2, n3}
	right := &Tree(int){n5, 6, n7}
	root := &Tree(int){n2, 4, right}

	a := [?]int{-1, -1, -1, -1, -1, -1, -1, -1}
	next := fill(root, a[:], 0)
	fmt.println(a, "next =", next)
	assert(a == [8]int{1, 2, 3, 4, 5, 6, 7, -1})
	assert(next == 7)

	// starting in the middle leaves the prefix alone, which is the original's first ensures
	b := [?]int{9, 9, 0, 0, 0, 0, 0, 0}
	next = fill(right, b[:], 2)
	fmt.println(b, "next =", next)
	assert(b == [8]int{9, 9, 5, 6, 7, 0, 0, 0})
	assert(next == 5)

	// a full array gets nothing written and returns len(a)
	c := [?]int{0, 0}
	next = fill(n7, c[:], 2)
	assert(next == 2 && c == [2]int{0, 0})
}
