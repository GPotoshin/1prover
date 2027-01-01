package residual

// Regular expression matching by residuals, the way Brzozowski does it: the residual of a regular expression r and a
// character c is the regular expression that accepts exactly the words w for which r accepts c followed by w. Walking the
// word and taking residuals at every character is then a matcher that builds new expressions instead of backtracking.
//
// Why3 clones regexp.Regexp for its type and its constructors, and its `mem w r` is over seq char. Here the expression is a
// struct with a `kind`, as in test/toccata/double_wp, and a word is a string. `mem` is over a range of the word, so that
// `mem w[i..] r` of the original is `mem_r(w, i, len(w), r)` and `mem (cons c w) r` is `mem_cons(c, w, len(w), r)`.

Kind :: enum {
	Empty_Re,
	Epsilon_Re,
	Char_Re,
	Alt_Re,
	Concat_Re,
	Star_Re,
}

Regexp :: struct {
	kind:        Kind,
	char:        u8,
	left, right: ^Regexp,
}

/* @Verif
nodes :: func(r: ^Regexp) -> Nat { 0 if r == nil else 1 + nodes(r.left) + nodes(r.right) }

// The words of r that run from `from` to `to` - 1 of the word w.
mem_r :: pred(w: string, from, to: Zahl, r: ^Regexp) -> bool {
	false if r == nil else switch r.kind {
	case .Empty_Re:   false
	case .Epsilon_Re: from == to
	case .Char_Re:    from + 1 == to && 0 <= from && from < len(w) && w[from] == r.char
	case .Alt_Re:     mem_r(w, from, to, r.left) || mem_r(w, from, to, r.right)
	case .Concat_Re:  exists k in from..=to :: mem_r(w, from, k, r.left) && mem_r(w, k, to, r.right)
	case .Star_Re:    from == to || exists k in from..=to :: mem_r(w, from, k, r.left) && mem_r(w, k, to, r)
	}
}

mem_w :: pred(w: string, r: ^Regexp) -> bool { mem_r(w, 0, len(w), r) }

// The same, with the character c in front of the word: Why3's `mem (cons c w) r`, which needs no string to be built here.
mem_cons :: pred(c: u8, w: string, to: Zahl, r: ^Regexp) -> bool {
	false if r == nil else switch r.kind {
	case .Empty_Re:   false
	case .Epsilon_Re: false
	case .Char_Re:    to == 0 && r.char == c
	case .Alt_Re:     mem_cons(c, w, to, r.left) || mem_cons(c, w, to, r.right)
	case .Concat_Re:  exists k in 0..=to :: mem_cons(c, w, k, r.left) && mem_r(w, k, to, r.right)
	case .Star_Re:    exists k in 0..=to :: mem_cons(c, w, k, r.left) && mem_r(w, k, to, r)
	}
}

mem_first :: pred(c: u8, w: string, r: ^Regexp) -> bool { mem_cons(c, w, len(w), r) }

// Whether r accepts the empty word, which is what Why3 writes `mem empty r`.
accepts_empty :: pred(r: ^Regexp) -> bool {
	false if r == nil else switch r.kind {
	case .Empty_Re:   false
	case .Epsilon_Re: true
	case .Char_Re:    false
	case .Alt_Re:     accepts_empty(r.left) || accepts_empty(r.right)
	case .Concat_Re:  accepts_empty(r.left) && accepts_empty(r.right)
	case .Star_Re:    true
	}
}
*/

// The constructors of the clone, and what they mean: each one is the case of `mem_r` that it builds.

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == false
empty_re :: proc() -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Empty_Re})
}

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == (from == to)
epsilon_re :: proc() -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Epsilon_Re})
}

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == (from + 1 == to && 0 <= from && from < len(w) && w[from] == c)
char_re :: proc(c: u8) -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Char_Re, char = c})
}

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == (mem_r(w, from, to, a) || mem_r(w, from, to, b))
alt :: proc(a, b: ^Regexp) -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Alt_Re, left = a, right = b})
}

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == (exists k in from..=to :: mem_r(w, from, k, a) && mem_r(w, k, to, b))
concat :: proc(a, b: ^Regexp) -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Concat_Re, left = a, right = b})
}

// @Verif ensures forall w: string, from, to: Zahl :: mem_r(w, from, to, result) == (from == to || exists k in from..=to :: mem_r(w, from, k, a) && mem_r(w, k, to, result))
star :: proc(a: ^Regexp) -> (result: ^Regexp) {
	return new_clone(Regexp{kind = .Star_Re, left = a})
}

/* @Verif
decreases nodes(r)
ensures result == accepts_empty(r)
ensures forall w: string, from: Zahl :: result == mem_r(w, from, from, r)
*/
accepts_epsilon :: proc(r: ^Regexp) -> (result: bool) {
	if r == nil do return false
	switch r.kind {
	case .Empty_Re:
		return false
	case .Epsilon_Re:
		return true
	case .Char_Re:
		return false
	case .Alt_Re:
		return accepts_epsilon(r.left) || accepts_epsilon(r.right)
	case .Concat_Re:
		return accepts_epsilon(r.left) && accepts_epsilon(r.right)
	case .Star_Re:
		return true
	}
	return false
}

// The residual: the same language as r, with one character taken off the front of every word.

/* @Verif
decreases nodes(r)
ensures forall w: string :: mem_w(w, result) == mem_first(c, w, r)
*/
residual :: proc(r: ^Regexp, c: u8) -> (result: ^Regexp) {
	if r == nil do return empty_re()
	switch r.kind {
	case .Empty_Re:
		return empty_re()
	case .Epsilon_Re:
		return empty_re()
	case .Char_Re:
		if r.char == c do return epsilon_re()
		return empty_re()
	case .Alt_Re:
		return alt(residual(r.left, c), residual(r.right, c))
	case .Concat_Re:
		r1 := residual(r.left, c)
		r2 := residual(r.right, c)
		if accepts_epsilon(r.left) {
			// Why3 asserts the whole language of the alternative here, which is the two cases of the split.
			return alt(concat(r1, r.right), r2)
		}
		return concat(r1, r.right)
	case .Star_Re:
		return concat(residual(r.left, c), r)
	}
	return empty_re()
}

// Walking the word, one residual per character, and then asking whether the expression accepts nothing at all.

/* @Verif
ensures result == mem_w(w, r)
*/
decide_mem :: proc(w: string, r: ^Regexp) -> (result: bool) {
	r2 := r
	/* @Verif
	invariant forall from: Zahl :: mem_r(w, from, len(w), r2) == mem_r(w, from, len(w), r)
	*/
	for i in 0..<len(w) {
		r2 = residual(r2, w[i])
	}
	return accepts_epsilon(r2)
}
