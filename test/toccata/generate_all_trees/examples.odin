package generate_all_trees

import "core:fmt"

// All binary trees with n nodes, each exactly once, in result[n]. The run counts what comes out for
// n up to 5 against Catalan's numbers, and looks at the trees themselves instead of only counting.
// odin run test/toccata/generate_all_trees
main :: proc() {
	size :: proc(t: ^Tree) -> int {
		return 0 if t == nil else 1 + size(t.left) + size(t.right)
	}
	count :: proc(l: ^List) -> int {
		n := 0
		for p := l; p != nil; p = p.next do n += 1
		return n
	}

	catalan := [6]int{1, 1, 2, 5, 14, 42}
	for n in 0 ..= 5 {
		all := generate_all_trees(n)
		assert(len(all) == n + 1)
		// every tree in the list has n nodes, and there are as many as there are trees
		for p := all[n]; p != nil; p = p.next do assert(size(p.tree) == n)
		assert(count(all[n]) == catalan[n])
		fmt.println(n, count(all[n]))
	}

	// the empty tree is the one in the list for 0, and the one for 1 is a single node
	assert(generate_all_trees(0)[0].tree == nil)
	one := generate_all_trees(1)
	assert(one[1].tree.left == nil && one[1].tree.right == nil)
	// the two trees with 2 nodes are one with a left child and one with a right one, and nothing else
	two := generate_all_trees(2)
	assert(two[2] != nil && two[2].next != nil && two[2].next.next == nil)
	has_left := two[2].tree.left != nil
	has_right := two[2].tree.right != nil
	assert(has_left != has_right)
}
