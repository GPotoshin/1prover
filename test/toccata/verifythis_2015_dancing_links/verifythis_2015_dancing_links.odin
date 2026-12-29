package verifythis_2015_dancing_links

// VerifyThis 2015, problem 3: dancing links (Why3 gallery, examples/verifythis_2015_dancing_links.mlw).
//
// Removing x from a doubly linked list is
//     L[R[x]] := L[x];  R[L[x]] := R[x];
// and putting it back is
//     L[R[x]] := x;     R[L[x]] := x;
// The original's `type dll = { prev: array int; next: array int; ghost n: int }` is the two arrays here; `n` is
// len(prev), which is also len(next), and that is the type's invariant, so it is a requires.

/* @Verif
// the two arrays have the same length, `length prev = length next = n`
same_size :: pred(prev, next: []int) -> bool { len(prev) == len(next) }

// `valid_in l i`: i is in the list, and its two neighbours point back at it
valid_in :: pred(prev, next: []int, i: int) -> bool {
	same_size(prev, next) && 0 <= i && i < len(prev) &&
	0 <= prev[i] && prev[i] < len(prev) && 0 <= next[i] && next[i] < len(prev) &&
	next[prev[i]] == i && prev[next[i]] == i
}

// `valid_out l i`: i has been taken out, and its neighbours now point at each other
valid_out :: pred(prev, next: []int, i: int) -> bool {
	same_size(prev, next) && 0 <= i && i < len(prev) &&
	0 <= prev[i] && prev[i] < len(prev) && 0 <= next[i] && next[i] < len(prev) &&
	next[prev[i]] == next[i] && prev[next[i]] == prev[i]
}

// `is_list l s`: s walks the circle, prev and next are the neighbours along it, and no element occurs twice.
// Why3 writes this over a `seq int`; here it is a slice, and `pos_in` is `nth s k`.
is_list :: pred(prev, next: []int, s: []int) -> bool {
	same_size(prev, next) &&
	(forall k in 0..<len(s) :: 0 <= s[k] && s[k] < len(prev)) &&
	(forall k in 0..<len(s) :: prev[s[k]] == s[len(s) - 1 if k == 0 else k - 1]) &&
	(forall k in 0..<len(s) :: next[s[k]] == s[0 if k + 1 == len(s) else k + 1]) &&
	(forall k in 0..<len(s), k2 in 0..<len(s) :: k != k2 ==> s[k] != s[k2])
}
// `is_list l (S.cons i s)`: the circle is i, then s[0], s[1], ... and back to i
is_list_cons :: pred(prev, next: []int, i: int, s: []int) -> bool {
	same_size(prev, next) && 0 <= i && i < len(prev) &&
	(forall k in 0..<len(s) :: 0 <= s[k] && s[k] < len(prev) && s[k] != i) &&
	(forall k in 0..<len(s), k2 in 0..<len(s) :: k != k2 ==> s[k] != s[k2]) &&
	next[i] == (s[0] if len(s) > 0 else i) &&
	prev[i] == (s[len(s) - 1] if len(s) > 0 else i) &&
	(forall k in 1..<len(s) :: prev[s[k]] == s[k - 1]) &&
	(forall k in 0..<len(s) - 1 :: next[s[k]] == s[k + 1]) &&
	(len(s) > 0 ==> prev[s[0]] == i) &&
	(len(s) > 0 ==> next[s[len(s) - 1]] == i)
}
*/

// @Verif requires is_disjoint(prev, next)
// @Verif requires is_disjoint(prev, s) && is_disjoint(next, s)
// @Verif requires valid_in(prev, next, i)
// @Verif requires is_list_cons(prev, next, i, s)
// @Verif ensures valid_out(prev, next, i)
// @Verif ensures is_list(prev, next, s)
remove :: proc(prev, next: []int, i: int, s: []int) {
	next[prev[i]] = next[i]
	prev[next[i]] = prev[i]
}

// @Verif requires is_disjoint(prev, next)
// @Verif requires is_disjoint(prev, s) && is_disjoint(next, s)
// @Verif requires valid_out(prev, next, i)
// @Verif requires is_list(prev, next, s)
// @Verif requires len(s) > 0
// @Verif requires next[i] == s[0] && next[i] != i
// @Verif ensures valid_in(prev, next, i)
// @Verif ensures is_list_cons(prev, next, i, s)
put_back :: proc(prev, next: []int, i: int, s: []int) {
	// @Verif assert prev[i] == s[len(s) - 1]
	// @Verif assert forall k in 0..<len(s) :: s[k] != i
	prev[next[i]] = i
	next[prev[i]] = i
}
