package ropes

import "core:fmt"

// odin run test/toccata/ropes
main :: proc() {
	hello := of_string("Hello, ")
	world := of_string("world!")
	r := concat(hello, world)
	assert(r.count == 13)
	assert(get(r, 0) == 'H')
	assert(get(r, 7) == 'w')
	assert(get(r, 12) == '!')

	// a substring of a rope: "lo, wo"
	mid := sub(r, 3, 6)
	assert(mid.count == 6)
	assert(get(mid, 0) == 'l')
	assert(get(mid, 5) == 'o')

	// walking a balanced rope gives the same characters as the string it was made from
	fib_check := fibonacci(10)
	assert(fib_check == 55)

	full := of_string("abcdefghijklmnopqrstuvwxyz")
	balanced := balance(full)
	assert(balanced.count == 26)
	text := make([]u8, 26)
	for i in 0 ..< 26 do text[i] = get(balanced, i)
	assert(string(text) == "abcdefghijklmnopqrstuvwxyz")

	// empty ropes and their lengths
	assert(is_empty(empty_rope()))
	assert(is_empty(of_string("")))
	assert(!is_empty(r))

	// a rope built by concatenating pieces one at a time
	acc: ^Rope
	for piece in ([]string{"r", "o", "p", "e"}) {
		acc = concat(acc, of_string(piece))
	}
	assert(acc.count == 4)
	assert(get(acc, 0) == 'r' && get(acc, 3) == 'e')

	// The larger bucket contains older leaves. Read it before the tail.
	ordered := balance(concat(acc, of_string("!")))
	want := "rope!"
	for i in 0..<len(want) do assert(get(ordered, i) == want[i])

	fmt.println(r.count, mid.count, balanced.count)
}
