package verifythis_2016_tree_traversal

import "core:fmt"

// odin run test/toccata/verifythis_2016_tree_traversal

// The shape of the tree of the example: the place 0 is the root, the places 1 and 2 are its sides, and 3..6 are the sides
// of those. With the elements 4 2 6 1 3 5 7 the tree is a search tree, and its in-order walk is 1 2 3 4 5 6 7.
//
//	          0 (4)
//	        /       \
//	    1 (2)       2 (6)
//	    /   \       /   \
//	 3 (1) 4 (3) 5 (5)  6 (7)
main :: proc() {
	// the shape, built by hand, so that a walk that changes it is noticed
	expected_shape :: proc() -> ^Shape {
		return new_clone(Shape{place = 0, left = new_clone(Shape{place = 1, left = new_clone(Shape{place = 3}), right = new_clone(Shape{place = 4})}), right = new_clone(Shape{place = 2, left = new_clone(Shape{place = 5}), right = new_clone(Shape{place = 6})})})
	}
	make_memory :: proc(left, right, parent: []int) {
		left[0], right[0], parent[0] = 1, 2, -1
		left[1], right[1], parent[1] = 3, 4, 0
		left[2], right[2], parent[2] = 5, 6, 0
		left[3], right[3], parent[3] = -1, -1, 1
		left[4], right[4], parent[4] = -1, -1, 1
		left[5], right[5], parent[5] = -1, -1, 2
		left[6], right[6], parent[6] = -1, -1, 2
	}
	// everything under the shape is marked
	all_marked_under :: proc(mark: []bool, s: ^Shape) -> bool {
		if s == nil do return true
		return mark[s.place] && all_marked_under(mark, s.left) && all_marked_under(mark, s.right)
	}
	// the memory the shape says it is: the same places, the same sides, the parents leading back
	matches :: proc(left, right, parent: []int, s: ^Shape, at, up: int) -> bool {
		if s == nil do return at < 0
		if at != s.place || parent[at] != up do return false
		if (left[at] < 0) != (right[at] < 0) do return false
		return matches(left, right, parent, s.left, left[at], at) && matches(left, right, parent, s.right, right[at], at)
	}
	// the elements in order, read recursively, as a check of what the walk gives
	wanted :: proc(value: []int, s: ^Shape, into: ^[dynamic]int) {
		if s == nil do return
		wanted(value, s.left, into)
		append(into, value[s.place])
		wanted(value, s.right, into)
	}

	left, right, parent := make([]int, 7), make([]int, 7), make([]int, 7)
	value := []int{4, 2, 6, 1, 3, 5, 7}
	marks := make([]bool, 7)
	make_memory(left, right, parent)
	shape := expected_shape()

	expected := make([dynamic]int, 0, 7)
	defer delete(expected)
	wanted(value, shape, &expected)
	fmt.println("the tree in order:", expected[:])

	// the walk with the rotations as its only stack
	mark_tree(left, right, parent, marks, shape, 0)
	fmt.println("mark_tree: all marked", all_marked_under(marks, shape), "the memory is the shape's", matches(left, right, parent, expected_shape(), 0, -1))
	assert(all_marked_under(marks, shape) && matches(left, right, parent, expected_shape(), 0, -1))

	// the in-order walk with the explicit stack
	out := make([]int, 7)
	in_order(value, shape, out)
	fmt.println("in_order:", out, "of", expected[:])
	assert(out[0] == 1 && out[1] == 2 && out[2] == 3 && out[3] == 4 && out[4] == 5 && out[5] == 6 && out[6] == 7)

	// and once more, over the memory the walk left as it was
	for i in 0..<7 do marks[i] = false
	mark_tree(left, right, parent, marks, shape, 0)
	assert(all_marked_under(marks, shape) && matches(left, right, parent, expected_shape(), 0, -1))

	// a tree of one place
	one_left, one_right, one_parent := make([]int, 1), make([]int, 1), make([]int, 1)
	one_value, one_marks, one_out := []int{42}, make([]bool, 1), make([]int, 1)
	one_left[0], one_right[0], one_parent[0] = -1, -1, -1
	one_shape := new_clone(Shape{place = 0})
	mark_tree(one_left, one_right, one_parent, one_marks, one_shape, 0)
	assert(one_marks[0] && one_left[0] == -1 && one_parent[0] == -1)
	in_order(one_value, one_shape, one_out)
	fmt.println("one place:", one_out)
	assert(one_out[0] == 42)
}
