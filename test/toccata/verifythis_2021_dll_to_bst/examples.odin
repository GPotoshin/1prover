package verifythis_2021_dll_to_bst

import "core:fmt"

// A doubly linked list of n nodes with the values 1..n in it.
build :: proc(n: int, prev, next: []int) -> int {
	for i in 0..<n {
		prev[i] = i - 1
		next[i] = i + 1
	}
	if n > 0 {
		next[n - 1] = -1
	}
	return 0 if n > 0 else -1
}

// odin run test/toccata/verifythis_2021_dll_to_bst
main :: proc() {
	n := 7
	prev := make([]int, n)
	defer delete(prev)
	next := make([]int, n)
	defer delete(next)

	head := build(n, prev, next)
	fmt.println("list of", size(next, head), "nodes, size_alt", size_alt(next, head))
	assert(size(next, head) == n && size_alt(next, head) == n)

	root := dll_to_bst(prev, next, head)
	fmt.println("root", root)
	// a balanced tree over 7 nodes has 3 as its root: index 3, the middle one
	assert(root == 3)

	out := make([]int, n)
	defer delete(out)
	at := inorder(prev, next, root, out, 0)
	fmt.println("in order", out[:])
	assert(at == n)
	// the in-order traversal of the tree gives the nodes back in increasing order
	for i in 0..<n {
		assert(out[i] == i)
	}

	// one node and none at all
	p1 := make([]int, 1)
	defer delete(p1)
	n1 := make([]int, 1)
	defer delete(n1)
	h1 := build(1, p1, n1)
	assert(size(n1, h1) == 1)
	assert(dll_to_bst(p1, n1, h1) == 0)
	r0, right0 := dll_to_bst_rec(p1, n1, h1, 0, 0)
	assert(r0 == -1 && right0 == h1)
}
