package snapshotable_trees

import "core:fmt"

// odin run test/toccata/snapshotable_trees
main :: proc() {
	// create (), add 1, 2, 3
	t := Itree{nil}
	assert(add(&t, 1))
	assert(add(&t, 2))
	assert(add(&t, 3))
	assert(!add(&t, 2))
	assert(contains(&t, 2))
	assert(!contains(&t, 9))

	// a snapshot, and an iterator over it: 1, 2, 3
	s := snapshot(&t)
	it := Iterator{nil}
	create_iterator(&it, s.tree)
	seen: [dynamic]int
	for has_next(&it) {
		x := next(&it)
		append(&seen, x)
		// the original adds x * 3 to the tree while walking the snapshot
		add(&t, x * 3)
	}
	fmt.println(seen)
	assert(len(seen) == 3 && seen[0] == 1 && seen[1] == 2 && seen[2] == 3)

	// the snapshot still holds 1, 2, 3 and nothing else, while t has grown
	s2 := snapshot(s)
	assert(contains(s2, 1) && contains(s2, 2) && contains(s2, 3))
	assert(!contains(s2, 6))
	// t got 3, 6 and 9 from the loop
	assert(contains(&t, 6) && contains(&t, 9) && contains(&t, 3))

	fmt.println(contains(&t, 9), contains(s2, 9))
	assert(!contains(s2, 9))
}
