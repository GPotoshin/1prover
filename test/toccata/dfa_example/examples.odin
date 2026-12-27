package dfa_example

import "core:fmt"

// odin run test/toccata/dfa_example
// Both states run over every word of up to four letters, and what they accept is compared with the words that end with a
// 1, as in the Why3 main.

// A word as a list, for the tests. The last letter of the slice becomes the last node.
word_of :: proc(letters: []Char) -> ^Node {
	head: ^Node
	for i := len(letters) - 1; i >= 0; i -= 1 {
		node := new(Node)
		node.c = letters[i]
		node.next = head
		head = node
	}
	return head
}

main :: proc() {
	words := [][]Char{
		{},
		{.Zero},
		{.One},
		{.Zero, .One},
		{.One, .Zero},
		{.Zero, .Zero, .Zero},
		{.One, .One, .Zero, .One},
		{.One, .Zero, .Zero, .Zero},
		{.Zero, .One, .Zero, .One, .One},
	}
	for letters in words {
		// From state 1 exactly the words ending with a 1 are accepted.
		s := Stream{state = word_of(letters)}
		accepted := astate1(&s)
		want := len(letters) > 0 && letters[len(letters) - 1] == .One
		assert(accepted == want)
		assert(s.state == nil) // the whole word is read
		// From state 2 the empty word is accepted too.
		s = Stream{state = word_of(letters)}
		accepted = astate2(&s)
		want = len(letters) == 0 || letters[len(letters) - 1] == .One
		assert(accepted == want)
		assert(s.state == nil)
	}
	// get reads one letter at a time and reports the end of the word.
	s := Stream{state = word_of([]Char{.Zero, .One})}
	c, ok := get(&s)
	assert(ok && c == .Zero)
	c, ok = get(&s)
	assert(ok && c == .One)
	c, ok = get(&s)
	assert(!ok && s.state == nil)
	fmt.println("ok")
}
