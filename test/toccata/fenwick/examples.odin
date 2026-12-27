package fenwick

import "core:fmt"

// The sums of every range of a list of numbers, kept as a tree: the numbers are the last ones in
// 'tree', and everything before them is the sum of its two children. query(from, to) is the sum of
// the numbers in [from, to), and add puts one on one of them.
// odin run test/toccata/fenwick
main :: proc() {
	values := [8]int{5, 0, 0, 7, 0, 0, 0, 2}
	tree := create(8)
	assert(len(tree) == 15) // 8 numbers and the 7 sums above them
	add(tree, 0, 5)
	add(tree, 3, 7)
	add(tree, 7, 2)
	fmt.println(tree)

	// every range, against a sum that is added up one number at a time
	for from in 0 ..= 8 {
		for to in from ..= 8 {
			want := 0
			for i in from ..< to do want += values[i]
			assert(query(tree, from, to) == want)
		}
	}

	// the numbers can change, and the ranges follow
	add(tree, 3, -4)
	fmt.println(query(tree, 0, 8), query(tree, 3, 4))
	assert(query(tree, 0, 8) == 10 && query(tree, 3, 4) == 3)
	add(tree, 0, -5) // and back to nothing there
	assert(query(tree, 0, 1) == 0 && query(tree, 0, 8) == 5)
}
