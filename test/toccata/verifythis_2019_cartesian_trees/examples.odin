package verifythis_2019_cartesian_trees

import "core:fmt"

// odin run test/toccata/verifythis_2019_cartesian_trees
main :: proc() {
	a := [?]int{3, 1, 4, 2}

	left := smaller_left(a[:])
	defer delete(left)
	fmt.println("smaller_left ", left[:])
	assert(left[0] == -1 && left[1] == -1 && left[2] == 1 && left[3] == 1)

	right := smaller_right(a[:])
	defer delete(right)
	fmt.println("smaller_right", right[:])
	assert(right[0] == 1 && right[1] == -1 && right[2] == 3 && right[3] == -1)

	// the tree, and its in-order traversal is the positions by increasing value
	n := len(a)
	dleft := make([]int, n)
	defer delete(dleft)
	dright := make([]int, n)
	defer delete(dright)
	construct_dirs(a[:], dleft, dright)
	fmt.println("left ", dleft[:], "right", dright[:])
	assert(find_smaller(a[:]) == 1)

	order := in_order(a[:])
	defer delete(order)
	fmt.println("in order", order[:])
	// the in-order traversal of the tree gives the positions in increasing order
	assert(order[0] == 0 && order[1] == 1 && order[2] == 2 && order[3] == 3)

	// every element but the root has its parent in the tree
	assert(par(a[:], dleft, dright, 0) == 1)
	assert(par(a[:], dleft, dright, 2) == 3)
	assert(par(a[:], dleft, dright, 3) == 1)
}
