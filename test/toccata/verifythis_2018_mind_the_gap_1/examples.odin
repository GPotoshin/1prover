package verifythis_2018_mind_the_gap_1

import "core:fmt"

// odin run test/toccata/verifythis_2018_mind_the_gap_1
main :: proc() {
	data := make([]u8, 4)
	g := Gap{l = 0, r = 4, growth = 4}

	insert(data, &g, 'a')
	insert(data, &g, 'b')
	insert(data, &g, 'c')
	fmt.println("content abc ->", string(data[:g.l]))
	assert(g.l == 3 && g.r == 4)

	left(data, &g)
	left(data, &g)
	fmt.println("after two lefts", string(data[:g.l]), g.l, g.r)
	assert(g.l == 1 && g.r == 2)

	delete_char(data, &g)
	fmt.println("after delete", string(data[:g.l]), g.l, g.r)
	assert(g.l == 0 && g.r == 2)

	// no room left in the hole: make some, then write
	fresh := grow(data, &g)
	delete(data)
	data = fresh
	fmt.println("after grow", len(data), g.l, g.r)
	assert(len(data) == 8 && g.l == 0 && g.r == 6)

	insert(data, &g, 'x')
	assert(g.l == 1 && data[0] == 'x')

	// the hole is wide enough for the rest of the alphabet
	for c in ([]u8{'y', 'z'}) {
		insert(data, &g, c)
	}
	assert(g.l == 3)
	fmt.println("content xyz ->", string(data[:g.l]))
	assert(string(data[:g.l]) == "xyz")

	// Force growth with text on both sides of the cursor.
	left(data, &g)
	bigger := insert_growing(data, &g)
	assert(string(bigger[:g.l]) == "xy" && string(bigger[g.r:]) == "zbc")
	delete(bigger)

	delete(data)
}
