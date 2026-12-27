package split_string

import "core:fmt"

// odin run test/toccata/split_string
main :: proc() {
	ss := split_string("a,b,c", ',', -1)
	assert(len(ss) == 3)
	assert(ss[0] == "a" && ss[1] == "b" && ss[2] == "c")

	// A limit of 2 stops after the first separator, and the rest stays one piece
	two := split_string("a,b,c", ',', 2)
	assert(len(two) == 2)
	assert(two[0] == "a" && two[1] == "b,c")

	// A limit of 1 gives the string back untouched
	one := split_string("a,b,c", ',', 1)
	assert(len(one) == 1 && one[0] == "a,b,c")

	// Nothing to split is one piece, and so are two separators in a row
	assert(len(split_string("abc", ',', -1)) == 1)
	assert(len(split_string("a,,b", ',', -1)) == 3)
	assert(len(split_string("", ',', -1)) == 1)

	assert(pieces("a,b,c", ',') == 3)
	fmt.println("split_string:", ss, two, one)
}
