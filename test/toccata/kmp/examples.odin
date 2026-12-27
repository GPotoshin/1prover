package kmp

import "core:fmt"

// odin run test/toccata/kmp
main :: proc() {
	// The border table of a pattern
	p := "abab"
	p_bytes := transmute([]u8) p
	next := initnext(p_bytes)
	fmt.println("initnext(\"abab\") =", next)
	assert(len(next) == 4)

	// Search: first occurrence of "abab" in "xxababxab"
	text := "xxababxab"
	text_bytes := transmute([]u8) text
	pos := kmp(p_bytes, text_bytes)
	fmt.println("kmp(\"abab\", \"xxababxab\") =", pos)
	assert(pos == 2)

	// Not present: returns len(a)
	q := "xyz"
	pos2 := kmp(transmute([]u8) q, text_bytes)
	fmt.println("kmp(\"xyz\", ...) =", pos2)
	assert(pos2 == len(text))

	// At the very start
	s := "xx"
	pos3 := kmp(transmute([]u8) s, text_bytes)
	assert(pos3 == 0)

	// Single character pattern
	c := "x"
	pos4 := kmp(transmute([]u8) c, text_bytes)
	assert(pos4 == 0)
}
