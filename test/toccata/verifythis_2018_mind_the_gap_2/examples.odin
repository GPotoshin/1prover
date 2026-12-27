package verifythis_2018_mind_the_gap_2

import "core:fmt"

// odin run test/toccata/verifythis_2018_mind_the_gap_2
main :: proc() {
	data := make([]u8, 4)
	b := Buffer{l = 0, r = 4}

	// the hole is at the beginning, so nothing is visible
	assert(len(data) - b.r + b.l == 0)

	insert(data, &b, 'a')
	insert(data, &b, 'b')
	insert(data, &b, 'c')
	insert(data, &b, 'd')
	fmt.println("visible", string(data[:b.l]), "hole", b.l, b.r)
	assert(b.l == 4 && b.r == 4)
	assert(string(data[:b.l]) == "abcd")

	// no room: grow adds k = 42 places
	fresh := grow(data, &b)
	delete(data)
	data = fresh
	fmt.println("after grow len", len(data), "hole", b.l, b.r)
	assert(len(data) == 46 && b.r == 46)
	assert(len(data) - b.r + b.l == 4)

	// move left twice and delete: the content loses its second character
	left(data, &b)
	left(data, &b)
	delete_char(data, &b)
	fmt.println("visible", string(data[:b.l]), "hole", b.l, b.r)
	assert(b.l == 1 && b.r == 44)
	assert(string(data[:b.l]) == "a")

	// right puts the character back in front
	right(data, &b)
	assert(b.l == 2)
	fmt.println("content", string(data[:2]))
	assert(data[0] == 'a' && data[1] == 'c')
}
