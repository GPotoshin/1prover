package disamb

Token :: enum { Int, Plus, Left, Right }

/* @Verif
// Every way to split it at a '+' is allowed, so 1 + 1 + 1 can be read in two ways.
is_sum :: pred(e: []Token) -> bool {
	e == {.Int} || len(e) >= 2 && e[0] == .Left && e[len(e) - 1] == .Right && is_sum(e[1:len(e) - 1]) ||
	exists i in 0..<len(e) :: e[i] == .Plus && is_sum(e[:i]) && is_sum(e[i + 1:])
}
// Only at the last '+' that isn't in brackets
is_left_sum :: pred(e: []Token) -> bool { is_term(e) || exists i in 0..<len(e) :: e[i] == .Plus && is_left_sum(e[:i]) && is_term(e[i + 1:]) }
is_term :: pred(e: []Token) -> bool { e == {.Int} || len(e) >= 2 && e[0] == .Left && e[len(e) - 1] == .Right && is_left_sum(e[1:len(e) - 1]) }

left_is_sum :: lemma(e: []Token) { ensures is_left_sum(e) || is_term(e) ==> is_sum(e) }
joined :: lemma(e: []Token, i: int) {
	requires 0 <= i && i < len(e) && e[i] == .Plus && is_left_sum(e[:i]) && is_left_sum(e[i + 1:])
	ensures is_left_sum(e)
	assert forall j in i+1..<len(e) :: e[j] == .Plus && is_left_sum(e[i+1:j]) ==> is_left_sum(e[:j])
}
same :: lemma(e: []Token) { ensures is_sum(e) == is_left_sum(e) }
*/
