package edit_distance

import "core:fmt"

// The Why3 example edit_distance: how many letters have to be inserted and deleted to turn one string into the other,
// one row of the table at a time, from the end towards the beginning.
// odin run test/toccata/edit_distance
main :: proc() {
	fmt.println("abc/abd:", distance("abc", "abd"), "kitten/sitting:", distance("kitten", "sitting"))
	assert(distance("", "") == 0)
	assert(distance("abc", "abc") == 0) // nothing to do
	assert(distance("abc", "") == 3) // delete everything
	assert(distance("", "abc") == 3) // insert everything
	assert(distance("abc", "abd") == 2) // delete the c, insert a d: no other edit is allowed
	assert(distance("kitten", "sitting") == 5)

	// It is a distance: symmetric, and never more than deleting all of a and inserting all of b
	pairs := [][2]string{{"", "x"}, {"a", "ab"}, {"abc", "abd"}, {"kitten", "sitting"}, {"same", "same"}}
	for p in pairs {
		d := distance(p[0], p[1])
		assert(d == distance(p[1], p[0]))
		assert(d <= len(p[0]) + len(p[1]))
	}
}
