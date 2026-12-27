package same_fringe

import "core:fmt"

// odin run test/toccata/same_fringe
main :: proc() {
	// Node (leaf a) b Empty and Node Empty a (leaf b), with a = 1 and b = 2: same fringe 1 2
	t1 := Tree{leaf(1), 2, nil}
	t2 := Tree{nil, 1, leaf(2)}
	assert(same_fringe(&t1, &t2))

	// Node (leaf a) b Empty and Node Empty b (leaf a): fringes 1 2 and 2 1 differ
	t3 := Tree{nil, 2, leaf(1)}
	assert(!same_fringe(&t1, &t3))

	// both empty
	assert(same_fringe(nil, nil))

	// a bigger pair with the same fringe in a different shape
	t4 := Tree{&Tree{leaf(1), 2, leaf(3)}, 4, nil}
	t5 := Tree{leaf(1), 2, &Tree{leaf(3), 4, nil}}
	assert(same_fringe(&t4, &t5))

	// and one that differs in the last element
	t6 := Tree{&Tree{leaf(1), 2, leaf(3)}, 5, nil}
	assert(!same_fringe(&t4, &t6))

	// the enumeration of t4 is the left spine 1 4, with the right subtrees still to be walked: the why3 enum of
	// `Next (leaf 1) 2 (Next 3 ...)`. Walking it the way eq_enum does gives the whole fringe.
	e := spine(&t4, nil)
	spine_values: [dynamic]int
	for it := e; it != nil; it = it.next do append(&spine_values, it.value)
	fmt.println(spine_values)
	assert(len(spine_values) == 3 && spine_values[0] == 1 && spine_values[1] == 2 && spine_values[2] == 4)
	assert(eq_enum(spine(&t4, nil), spine(&t5, nil)))

	fmt.println(same_fringe(&t1, &t2), same_fringe(&t1, &t3), same_fringe(&t4, &t6))
}
