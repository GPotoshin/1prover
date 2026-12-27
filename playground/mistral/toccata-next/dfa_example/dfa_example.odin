package dfa_example

import "core:fmt"

// A two-state DFA over the alphabet {0, 1} that accepts the words ending with a 1, read from a
// stream one letter at a time. The two states call each other, as in the original.
//
//	           --------- 1 -------->
//	  +- state 1                    state 2-------+
//	  |    ^   <-------- 0 ---------   ^          |
//	  +-0--/                           \----- 1 --+
//
// Ported from https://toccata.gitlabpages.inria.fr/toccata/gallery/dfa_example.en.html

Char :: enum { Zero, One }

// A word is a list of letters, as in the original; nil is the empty word.
Node :: struct {
	c:    Char,
	next: ^Node,
}

// The unread input. The original keeps it in a global; here it is handed on, as in cursor_examples.
Stream :: struct {
	state: ^Node,
}

/* @Verif
// r1 of the original, (0|1)*1: the words that end with a 1. The regexp theory is not ported,
// this pred says directly what its lemma ends_with_one proves.
in_r1 :: pred(w: ^Node) -> bool { false if w == nil else w.c == .One if w.next == nil else in_r1(w.next) }

// r2 of the original, the empty word or r1.
in_r2 :: pred(w: ^Node) -> bool { w == nil || in_r1(w) }

// How long a word is; the measure that the recursion of the two states decreases.
length :: pred(w: ^Node) -> Nat { 0 if w == nil else 1 + length(w.next) }

// Prepending a letter does not change how a word ends. These are the four lemmas of the
// original, stated without the regexps: z is the word w with one more letter in front.
zero_w_in_r1 :: lemma(w, z: ^Node) { requires z != nil && z.c == .Zero && z.next == w ensures in_r1(z) == in_r1(w) }
one_w_in_r1 :: lemma(w, z: ^Node) { requires z != nil && z.c == .One && z.next == w ensures in_r1(z) == in_r2(w) }
zero_w_in_r2 :: lemma(w, z: ^Node) { requires z != nil && z.c == .Zero && z.next == w ensures in_r2(z) == in_r1(w) }
one_w_in_r2 :: lemma(w, z: ^Node) { requires z != nil && z.c == .One && z.next == w ensures in_r2(z) == in_r2(w) }
*/

// One letter of the input, or ok = false when the word is over. The None of the original is ok = false.
// @Verif ensures ok ==> old(s.state) != nil && c == old(s.state).c && s.state == old(s.state).next
// @Verif ensures !ok ==> old(s.state) == nil && s.state == nil
get :: proc(s: ^Stream) -> (c: Char, ok: bool) {
	if s.state == nil do return .Zero, false
	c = s.state.c
	s.state = s.state.next
	return c, true
}

// State 1: the last letter was a 0, or nothing was read yet. Accepts iff the word ends with a 1.
// The stream must exist. A pointer that is written through is the variable of its caller and never
// nil here, but a clause cannot compare it with nil, so the requires reads the stream instead.
// @Verif requires s.state == s.state
// @Verif ensures result == (s.state == nil && in_r1(old(s.state)))
// @Verif decreases length(s.state)
astate1 :: proc(s: ^Stream) -> bool {
	c, ok := get(s)
	if !ok do return false
	if c == .Zero do return astate1(s)
	return astate2(s)
}

// State 2: the last letter was a 1. Accepts iff the rest is empty or ends with a 1.
// @Verif requires s.state == s.state
// @Verif ensures result == (s.state == nil && in_r2(old(s.state)))
// @Verif decreases length(s.state)
astate2 :: proc(s: ^Stream) -> bool {
	c, ok := get(s)
	if !ok do return true
	if c == .Zero do return astate1(s)
	return astate2(s)
}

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

// odin run playground/mistral/toccata-next/dfa_example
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
