package dyck

Paren :: enum { L, R }

Word :: struct {
	letter: Paren,
	next: ^Word,
}

/* @Verif
// What is before 'rest' is a Dyck word: nothing, or L, a Dyck word, R and another Dyck word.
is_dyck :: pred(w, rest: ^Word) -> bool {
	w == rest || w != nil && w.letter == .L && exists r: ^Word :: r != nil && r.letter == .R && is_dyck(w.next, r) && is_dyck(r.next, rest)
}
length :: func(w: ^Word) -> Nat { 0 if w == nil else 1 + length(w.next) }

rest_is_not_longer :: lemma(w, rest: ^Word) { requires is_dyck(w, rest) ensures length(rest) <= length(w) }
*/

// What is left after the longest Dyck word at the beginning
// @Verif ensures ok ==> is_dyck(w, rest) && is_end(rest)
// @Verif ensures forall r: ^Word :: is_dyck(w, r) && is_end(r) ==> ok && r == rest
// @Verif decreases length(w)
after_dyck_word :: proc(w: ^Word) -> (rest: ^Word, ok: bool) {
	if is_end(w) do return w, true
	rest, ok = after_dyck_word(w.next)
	if !ok || rest == nil do return nil, false
	return after_dyck_word(rest.next)
}

is_end :: proc(rest: ^Word) -> bool { return rest == nil || rest.letter == .R }

// @Verif ensures result == is_dyck(w, nil)
is_dyck_word :: proc(w: ^Word) -> bool {
	rest, ok := after_dyck_word(w)
	return ok && rest == nil
}
