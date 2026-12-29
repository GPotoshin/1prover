package verifythis_2024_challenge0

import "core:fmt"

// odin run test/toccata/verifythis_2024_challenge0
main :: proc() {
	// Why3's test_delete and test_insert, on the strings the source names.
	lizard := new_clone(Rope{text = "lizard", weight = 0, left = nil, right = nil})
	lard := test_delete(lizard)
	assert(str_len(lard) == 4)
	again := test_insert(lard)
	assert(str_len(again) == 6)
	fmt.println("lizard -> delete(1, 2) -> insert(1, \"iz\") gives a rope of", str_len(again), "characters")

	// A tree built by hand: "ab" and "cd" under one node, which is "abcd".
	ab := new_clone(Rope{text = "ab", weight = 0, left = nil, right = nil})
	cd := new_clone(Rope{text = "cd", weight = 0, left = nil, right = nil})
	abcd := concat(ab, cd)
	assert(str_len(abcd) == 4)
	assert(abcd.weight == 2, "the weight of a node is the length of its left child")

	// Descending into a child of the same byte length must still terminate.
	empty_leaf := new_clone(Rope{})
	prefix, suffix := split(concat(empty_leaf, concat(abcd, empty_leaf)), 1)
	assert(str_len(prefix) == 1 && str_len(suffix) == 3)

	// Cutting the tree in the middle of its left leaf, and at the node's own boundary.
	left, right := split(abcd, 1)
	assert(str_len(left) == 1 && str_len(right) == 3)
	left2, right2 := split(abcd, 2)
	assert(str_len(left2) == 2 && str_len(right2) == 2)
	left3, right3 := split(abcd, 0)
	assert(str_len(left3) == 0 && str_len(right3) == 4)
	fmt.println("split of abcd at 1, 2 and 0 all give the right lengths")

	// Deleting everything, and inserting into the middle.
	empty := delete(abcd, 0, 4)
	assert(str_len(empty) == 0)
	bigger := insert(abcd, 2, "XY")
	assert(str_len(bigger) == 6)
	fmt.println("delete(0, 4) is empty, insert(2, \"XY\") has 6 characters")

	// concat2 joins two short leaves into one.
	short := concat2(ab, cd)
	assert(str_len(short) == 4)
	assert(short.left == nil && short.right == nil, "two short leaves became one leaf")
	fmt.println("verifythis_2024_challenge0: all assertions hold")
}
