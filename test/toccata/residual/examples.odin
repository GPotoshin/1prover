package residual

import "core:fmt"
import "core:strings"

// odin run test/toccata/residual

// A backtracking matcher straight from the meaning of a regular expression, to check the residuals against.
has :: proc(w: string, from, to: int, r: ^Regexp) -> bool {
	if r == nil do return false
	switch r.kind {
	case .Empty_Re:
		return false
	case .Epsilon_Re:
		return from == to
	case .Char_Re:
		return from + 1 == to && w[from] == r.char
	case .Alt_Re:
		return has(w, from, to, r.left) || has(w, from, to, r.right)
	case .Concat_Re:
		for k in from..=to do if has(w, from, k, r.left) && has(w, k, to, r.right) do return true
		return false
	case .Star_Re:
		if from == to do return true
		for k in from..=to do if has(w, from, k, r.left) && has(w, k, to, r) do return true
		return false
	}
	return false
}

// a+ b, as a concatenation of a star and a character.
of :: proc() -> ^Regexp {
	a := star(char_re('a'))
	return concat(concat(a, char_re('b')), char_re('b'))
}

main :: proc() {
	// a* bb
	r := of()
	words := []string{"bb", "abb", "aaabb", "b", "ab", "", "baaabb", "abbb", "bbbb"}
	for w in words {
		by_residual := decide_mem(w, r)
		by_meaning := has(w, 0, len(w), r)
		assert(by_residual == by_meaning)
	}
	assert(decide_mem("aaabb", r) && !decide_mem("ab", r))

	// (a|b)* abb  is the classic one; with a small alphabet, the residuals stay small.
	any := star(alt(char_re('a'), char_re('b')))
	target := concat(any, concat(char_re('a'), concat(char_re('b'), char_re('b'))))
	for w in ([]string{"abb", "aabb", "ababb", "babb", "ab", "abba", "bbabb"}) {
		assert(decide_mem(w, target) == has(w, 0, len(w), target))
	}
	assert(decide_mem("abb", target) && decide_mem("babb", target) && !decide_mem("ab", target))

	// The residual of a character on a character is epsilon or nothing, and the empty expression takes nothing.
	c := residual(char_re('x'), 'x')
	assert(accepts_epsilon(c) && accepts_epsilon(residual(star(char_re('x')), 'q')) == false)
	assert(!accepts_epsilon(residual(epsilon_re(), 'x')))
	assert(!decide_mem("", empty_re()))

	fmt.println(decide_mem("aaabb", r), accepts_epsilon(residual(char_re('x'), 'x')), strings.repeat("a", 3))
	assert(decide_mem("aaabb", r) && !decide_mem("ab", r))
}
