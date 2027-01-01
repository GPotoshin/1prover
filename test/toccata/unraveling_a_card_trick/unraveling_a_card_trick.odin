package unraveling_a_card_trick

// Unraveling a Card Trick (Why3 gallery, examples/unraveling_a_card_trick.mlw). Hoare and Shankar, "Time for Verification",
// LNCS 6200, 2010. The deck is n blocks of m cards, each block being 0, 1, ..., m-1 in order; cut it anywhere, riffle
// shuffle the two halves together, and every block of the result is a permutation of 0, 1, ..., m-1.
//
// The gallery page has two parts. `GilbreathCardTrickPure` is the theorem, and its proof rests on the axiom
// `gilbreath_card_trick`, which is left as "TODO: prove it!" in the original itself. `GilbreathCardTrick` is the program
// below: cut the deck, then shuffle it by repeatedly popping from one of the two halves onto a third stack.
//
// `shuffle` is an inductive relation in Why3, so it is written here as a recursion on c, the merged deck: c is a riffle
// shuffle of a and b when it can be built by taking the next card from a or from b, one at a time.

Deck :: struct {
	value: int,
	next:  ^Deck,
}

// m and n of the original are the constants `m` and `n` it is axiomatised with: `constant m: int` with `0 < m`, and
// `constant n: int` with `0 <= n`. Here they are the arguments the two predicates need.

/* @Verif
length :: func(l: ^Deck) -> Nat { 0 if l == nil else 1 + length(l.next) }
same :: pred(a, b: ^Deck) -> bool { (a == nil && b == nil) || (a != nil && b != nil && a.value == b.value && same(a.next, b.next)) }
rev :: func(l, onto: ^Deck) -> ^Deck { decreases l  onto if l == nil else rev(l.next, &Deck{l.value, onto}) }

// `shuffle a b c`: c is a riffle shuffle of a and b -- the cards of c come from a or from b, in order
shuffle :: pred(a, b, c: ^Deck) -> bool {
	decreases length(c)
	(a == nil && same(b, c)) ||
	(b == nil && same(a, c)) ||
	(a != nil && b != nil && c != nil &&
	 ((c.value == a.value && shuffle(a.next, b, c.next)) || (c.value == b.value && shuffle(a, b.next, c.next))))
}

reflexive :: lemma(a: ^Deck) {
	decreases a
	ensures same(a, a)
}

take_right :: lemma(a, b, c: ^Deck, x: int) {
	requires shuffle(a, b, c)
	ensures shuffle(a, &Deck{x, b}, &Deck{x, c})
}

finish_right :: lemma(a, b, c, rest: ^Deck) {
	requires shuffle(a, b, c)
	decreases rest
	use take_right(a, b, c, rest.value)
	ensures shuffle(a, rev(rest, b), rev(rest, c))
}

// `suit_ordered a n m`: the deck is n blocks, each being 0, 1, ..., m-1 in order
suit_ordered :: pred(a: []int, n: int, m: int) -> bool {
	len(a) == n * m && forall i in 0..<n :: forall j in 0..<m :: a[i * m + j] == j
}
// `suit_sorted b n m`: every block of the deck is a permutation of 0, 1, ..., m-1
suit_sorted :: pred(b: []int, n: int, m: int) -> bool {
	len(b) == n * m &&
	(forall i in 0..<n * m :: 0 <= b[i] && b[i] < m) &&
	(forall i in 0..<n :: forall j1 in 0..<m :: forall j2 in 0..<m :: j1 != j2 ==> b[i * m + j1] != b[i * m + j2])
}

// The original's `axiom gilbreath_card_trick` -- the theorem of the paper, and marked "TODO: prove it!" in the gallery
// source itself -- is not a lemma here, because it is not provable from these definitions and stating it as one would be
// an unproved axiom dressed as a goal. FRICTIONS.md says what it would need.
*/

// The original's `shuffle (a b: t int)`: while either half still has a card, move the top of one of them onto c. Why3
// leaves the choice to `any bool`; here it takes from a whenever a still has a card, which is one legal interleaving.
// @Verif ensures shuffle(rev(a, nil), rev(b, nil), result)
// @Verif ensures length(result) == length(a) + length(b)
shuffle_stacks :: proc(a, b: ^Deck) -> ^Deck {
	// Finish the remaining pops conceptually to describe the final deck at each step.
	c: ^Deck = nil
	pa, pb := a, b
	// @Verif use reflexive(rev(a, nil))
	// @Verif use finish_right(rev(a, nil), nil, rev(a, nil), b)
	/* @Verif
	invariant shuffle(rev(a, nil), rev(b, nil), rev(pb, rev(pa, c)))
	invariant length(pa) + length(pb) + length(c) == length(a) + length(b)
	decreases length(pa) + length(pb)
	*/
	for pa != nil || pb != nil {
		if pa != nil {
			c = new_clone(Deck{pa.value, c})
			pa = pa.next
		} else {
			c = new_clone(Deck{pb.value, c})
			pb = pb.next
		}
	}
	return c
}

// The original's `card_trick (a: t int)`: cut the deck into c and d, then shuffle.
// @Verif requires n > 0 && m > 0 && 0 <= cut && cut <= n * m && length(a) == n * m
// @Verif ensures length(result) == n * m
// @Verif decreases length(a)
card_trick :: proc(a: ^Deck, cut, n, m: int) -> ^Deck {
	c, d: ^Deck
	rest := a
	/* @Verif
	invariant length(rest) + length(d) == length(a)
	invariant 0 <= i && i <= cut
	decreases cut - i
	*/
	for i in 0 ..< cut {
		if rest == nil do break
		d = new_clone(Deck{rest.value, d})
		rest = rest.next
	}
	c = rest
	return shuffle_stacks(c, d)
}

// @Verif ensures result == rev(l, onto)
// @Verif decreases length(l)
reverse :: proc(l, onto: ^Deck) -> ^Deck {
	if l == nil do return onto
	return reverse(l.next, new_clone(Deck{l.value, onto}))
}

// @Verif ensures length(result) == len(values)
deck_of :: proc(values: []int) -> ^Deck {
	head: ^Deck = nil
	for i := len(values) - 1; i >= 0; i -= 1 {
		head = new_clone(Deck{values[i], head})
	}
	return head
}
