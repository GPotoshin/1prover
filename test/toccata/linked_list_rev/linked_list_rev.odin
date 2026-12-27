package linked_list_rev

// In-place linked-list reversal (Why3 gallery, examples/linked_list_rev.mlw). The original walks a heap of locations:
// `type loc`, `val constant null`, a `map loc loc` for the next pointers, and `acc`/`upd` to read and write one of them,
// with `list_seg p next lM null` as the inductive predicate that says the segment from p follows next to null.
//
// Odin has the same three things in one array: a location is an index, null is -1, and next[p] is the follower of p, so
// next is exactly the map loc loc of the original. The code of app and in_place_reverse is the original's, with acc and
// upd written as next[p]. What the ghost lists of the original say (pM and rM, and the reverse at the end) has no
// notation here, so the clauses state that the segment still ends, not that it is the reversal.

/* @Verif
// Why3: inductive list_seg p next lM null. Here the same walk, "from p the next pointers end at null". There is no
// decreases to give: next[p] is any location, so the walk is not on a smaller parameter, it is the absence of a cycle.
segment :: pred(next: []int, p: Zahl) -> bool { p == -1 || (0 <= p && p < len(next) && segment(next, next[p])) }
*/

/* @Verif
requires segment(next, l1)
ensures segment(next, result)
*/
app :: proc(next: []int, l1, l2: int) -> int {
	if l1 == -1 do return l2
	p := l1
	// Why3: while not (eq_loc (acc next !p) null) do p := acc next !p
	/* @Verif
	invariant segment(next, p)
	*/
	for next[p] != -1 {
		p = next[p]
	}
	// Why3: upd next !p l2
	next[p] = l2
	return l1
}

/* @Verif
requires segment(next, l)
ensures segment(next, result)
*/
in_place_reverse :: proc(next: []int, l: int) -> int {
	p := l
	r := -1 // null
	/* @Verif
	invariant segment(next, p) && segment(next, r)
	*/
	for p != -1 {
		n := next[p]
		// Why3: upd next !p !r; r := !p; p := n
		next[p] = r
		r = p
		p = n
	}
	return r
}
