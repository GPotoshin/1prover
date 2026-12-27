package wrap_lines

import "core:fmt"

// A mutable copy of a text, since the text is walked over and changed.
bytes :: proc(s: string) -> []u8 {
	b := make([]u8, len(s))
	copy(b, s)
	return b
}

// odin run test/toccata/wrap_lines
main :: proc() {
	// A text without newlines: wrap it at ten characters.
	orig := bytes("the quick brown fox jumps over the lazy dog")
	text := bytes("the quick brown fox jumps over the lazy dog")
	wrap_lines(text, 10)
	fmt.println(string(text))
	assert(index_of(text, newline, 0) >= 0, "at least one line was broken")
	// Every line but the last has at least ten characters, as at_least_line_length says.
	start := -1
	for i in 0..<len(text) {
		if text[i] == newline {
			assert(i - start >= 10, "a line is shorter than line_length")
			start = i
		}
	}
	// No character changed except a space that became a newline.
	for i in 0..<len(text) {
		if text[i] != orig[i] {
			assert(orig[i] == space && text[i] == newline)
		}
	}

	// index_of: found, not found, and the last position.
	abc := bytes("a b c")
	assert(index_of(abc, space, 0) == 1)
	assert(index_of(abc, space, 2) == 3)
	assert(index_of(abc, space, 4) == -1)
	assert(index_of(abc, 'a', 1) == -1)

	// wrap_lines_plus: a text whose spaces are all worth breaking, one where none is.
	t2 := bytes("aaaa bbbb cccc")
	wrap_lines_plus(t2, 3)
	fmt.println(string(t2))
	assert(index_of(t2, newline, 0) >= 0, "a space became a newline")

	t3 := bytes("short")
	wrap_lines_plus(t3, 20)
	assert(string(t3) == "short", "nothing to break")

	// A text that already has a newline in it.
	src := "one two three\nfour five six seven"
	t4 := bytes(src)
	wrap_lines_plus(t4, 5)
	fmt.println(string(t4))
	assert(len(t4) == len(src), "only spaces become newlines")
	for i in 0..<len(t4) {
		if t4[i] != src[i] {
			assert(src[i] == space && t4[i] == newline, "only a space became a newline")
		}
	}
	fmt.println("wrap_lines: all assertions hold")
}
