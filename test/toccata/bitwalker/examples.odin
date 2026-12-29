package bitwalker

import "core:fmt"

// odin run test/toccata/bitwalker
main :: proc() {
	// poke and peek a single bit of a word
	v: u64 = 0
	v = poke_64bit(v, 3, true) // set bit 3 from the left = bit 60
	assert(peek_64bit(v, 3) == true)
	assert(peek_64bit(v, 0) == false)

	// poke and peek a bit of a byte
	b: u8 = 0
	b = poke_8bit(b, 0, true) // leftmost bit = bit 7
	assert(b == 0x80)
	assert(peek_8bit(b, 0) == true)
	assert(peek_8bit(b, 7) == false)

	// a stream of bytes: write 12 bits, read them back
	stream := make([]u8, 4)
	for i in 0 ..< 4 do stream[i] = 0
	code := poke(0, 12, stream, 0b101100111100)
	assert(code == 0)
	back := peek(0, 12, stream)
	fmt.println("pokethenpeek 12 bits:", back)
	assert(back == 0b101100111100)

	// peekthenpoke changes nothing
	before := peek(0, 12, stream)
	peekthenpoke(0, 12, stream)
	after := peek(0, 12, stream)
	assert(before == after)

	// pokethenpeek returns the value written
	got := pokethenpeek(0, 8, stream, 0xAB)
	assert(got == 0xAB)

	full: [9]u8
	assert(pokethenpeek(3, 64, full[:], max(u64)) == max(u64))
	assert(poke(3, 0, full[:], 1) == -2)
	assert(poke(3, 0, full[:], 0) == 0)
	assert(peek(3, 64, full[:]) == max(u64))

	// past the end: poke returns -1
	code2 := poke(100, 8, stream, 0)
	assert(code2 == -1)
}
