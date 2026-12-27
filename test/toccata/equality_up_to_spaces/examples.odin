package equality_up_to_spaces

import "core:fmt"

// The Why3 example equality_up_to_spaces: two strings are the same once the spaces are taken out, walking both with an
// index and skipping the spaces as they turn up.
// odin run test/toccata/equality_up_to_spaces
main :: proc() {
	// Spaces can be anywhere, and adding some does not change the answer.
	assert(equal_up_to_spaces("a b", "ab"))
	assert(equal_up_to_spaces("  a  b  ", " a b"))
	assert(equal_up_to_spaces("", "   "))
	assert(equal_up_to_spaces("   ", "")) // nothing on either side but spaces
	assert(equal_up_to_spaces("", ""))
	assert(equal_up_to_spaces("hello", "hello"))

	// A space is only skipped, it does not stand for anything else.
	assert(!equal_up_to_spaces("a b", "a  c"))
	assert(!equal_up_to_spaces("ab", "ba")) // the same letters, another order
	assert(!equal_up_to_spaces("ab", "a")) // one letter missing
	assert(!equal_up_to_spaces("a", "ab"))
	fmt.println("equality_up_to_spaces: \"a b\" == \"  ab\", \"ab\" != \"ba\", \"\" == \"   \"")
}
