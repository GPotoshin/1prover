package proper_cuts

// Proper cuts: every way of taking a list apart in two pieces, as a list of pairs of lists.
//
// For a list x :: r the cuts are the one that keeps the whole list in the right piece, and the cuts of r with x put in front
// of their left piece. Why3 writes the second part with `map (cons x)` over the cuts of r, which is `cons_all` here, and
// says what a cut is with two predicates: `cut_of` for l1 ++ l2 = l and `has` for a pair being in the list of cuts.
//
// Why3 also proves `distinct` of the resulting list and that `cons x` is injective; those are the clauses of `distinct_cuts`
// and of `cons_all`, and 1prover gets the second one as a `forall ... <-> exists ...` clause.

List :: struct($T: typeid) {
	first: T,
	rest:  ^List(T),
}

Cut :: struct($T: typeid) {
	left:  ^List(T),
	right: ^List(T),
}

Cuts :: struct($T: typeid) {
	cut:  Cut(T),
	rest: ^Cuts(T),
}

/* @Verif
same :: pred(a, b: ^List($T)) -> bool { (a == nil && b == nil) || (a != nil && b != nil && a.first == b.first && same(a.rest, b.rest)) }

// Why3's `cut l1 l2 l`, which is `l1 ++ l2 = l`.
cut_of :: pred(l1, l2, l: ^List($T)) -> bool {
	(l1 == nil && l2 == l) || (l1 != nil && l != nil && l1.first == l.first && cut_of(l1.rest, l2, l.rest))
}

has :: pred(c: ^Cuts($T), l1, l2: ^List($T)) -> bool {
	c != nil && ((same(c.cut.left, l1) && c.cut.right == l2) || has(c.rest, l1, l2))
}

// What Why3 says of the result of the whole function: the pairs are all different, and they are exactly the cuts.
proper_cuts :: pred(c: ^Cuts($T), l: ^List($T)) -> bool {
	(forall l1, l2: ^List($T) :: has(c, l1, l2) == cut_of(l1, l2, l)) &&
	distinct_cuts(c)
}

// No pair is in the rest of the list, twice over.
distinct_cuts :: pred(c: ^Cuts($T)) -> bool { c == nil || (!has(c.rest, c.cut.left, c.cut.right) && distinct_cuts(c.rest)) }

// Why3 says this of `map (cons x)`: what the new list holds is the old one with x in front of every left piece. That is
// injectivity of `cons x` and the shape of the image in one clause.
cons_after :: pred(before, after: ^Cuts($T), x: T) -> bool {
	forall l1, l2: ^List($T) :: has(after, l1, l2) == (l1 != nil && l1.first == x && has(before, l1.rest, l2))
}
*/

// @Verif ensures distinct_cuts(cuts) ==> distinct_cuts(result)
// @Verif ensures cons_after(cuts, result, x)
cons_all :: proc(cuts: ^Cuts($T), x: T) -> (result: ^Cuts(T)) {
	if cuts == nil do return nil
	return new_clone(Cuts(T){Cut(T){new_clone(List(T){x, cuts.cut.left}), cuts.cut.right}, cons_all(cuts.rest, x)})
}

/* @Verif
ensures proper_cuts(result, l)
decreases l
*/
proper_cuts_of :: proc(l: ^List($T)) -> (result: ^Cuts(T)) {
	if l == nil {
		// The one cut of the empty list: nothing on either side.
		return new_clone(Cuts(T){Cut(T){nil, nil}, nil})
	}
	// First the cuts of the tail, then x in front of every left piece, and then the cut that keeps the whole list.
	pr := proper_cuts_of(l.rest)
	r := cons_all(pr, l.first)
	// @Verif assert distinct_cuts(r) && !has(r, nil, l)
	// @Verif assert forall a, b: ^List($T) :: has(r, a, b) == (a != nil && a.first == l.first && cut_of(a.rest, b, l.rest))
	result = new_clone(Cuts(T){Cut(T){nil, l}, r})
	// @Verif assert distinct_cuts(result)
	return
}
