package duplets

import "core:fmt"

// The Why3 example duplets: n + 2 numbers below n, two of them there twice. One pass, with a table of what has already
// been seen.
// odin run test/toccata/duplets
main :: proc() {
	// Below 2: 0 and 1, each of them twice.
	a := [?]int{0, 1, 1, 0}
	x, y := duplets(a[:], 2)
	fmt.println(a[:], "->", x, y)
	assert(x == 1 && y == 0) // the first double seen is 1, then 0

	// Below 3: 1 and 2 are the ones there twice, 0 only once.
	b := [?]int{1, 2, 1, 2, 0}
	x, y = duplets(b[:], 3)
	fmt.println(b[:], "->", x, y)
	assert(x == 1 && y == 2)

	// Below 3, with the doubles far apart and the two numbers the other way round.
	c := [?]int{2, 0, 2, 0, 1}
	x, y = duplets(c[:], 3)
	fmt.println(c[:], "->", x, y)
	assert(x == 2 && y == 0)
}
