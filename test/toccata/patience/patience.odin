package patience

/*
The Why3 gallery entry `patience`, VSCOMP 2014 problem 1. Cards are played one at a time onto a row of piles: a card
goes on the top of the leftmost pile whose top card is no less than it, and when no pile takes it, it starts a new pile
at the end of the row. The row is a stack of piles, and the number of piles at the end is the length of the longest
increasing subsequence of the cards.

Why3 writes the row as `list (list card)`. Here `Cards` is its `list card` -- both the input and one pile, top first --
and `Stacks` is its `list (list card)`, where a nil pile is the empty pile that its `wf_stacks` forbids. Nothing is ever
changed: a played pile keeps the ones below it, so `push_card` walks the row and keeps in `acc` the piles it has passed,
exactly as Why3's does, and `rev_append` hands those back.

Why3's second module, `PatienceAbstract`, keeps the same game in a ghost state of maps -- positions, stack sizes and,
for every card, the card that went before it -- and proves the two theorems about the result from a pigeonhole argument
on that state. Odin has no ghost record, no `s.values[idx <- c]` update on a map and no `exception Return`, so the
proof from the ghost state is in FRICTIONS.md; the two theorems it states about the result are stated here on the piles,
over sequences that are lists instead of numbered maps.
*/

// A card is Why3's `type card = int`; a node is a card with the card below it, or with the rest of the input after it.
// This is its `list card`, the top card first, and it is both the input of the game and one pile of the row.
Cards :: struct {
	card:  int,
	under: ^Cards,
}

// Why3: list (list card), the stack of piles. A pair of the pile and the piles to its right.
Stacks :: struct {
	cards: ^Cards, // the pile; nil is an empty pile, which `wf_stacks` forbids
	rest:  ^Stacks,
}

/* @Verif
// Every pile has at least one card.
// Why3: match stacks with Nil -> true | Cons Nil _ -> false | Cons (Cons _ _) rem -> wf_stacks rem
wf_stacks :: pred(stacks: ^Stacks) -> bool { stacks == nil || (stacks.cards != nil && wf_stacks(stacks.rest)) }

// Why3's list.RevAppend.rev_append: the piles of a, backwards, in front of b.
rev_append_stacks :: func(a, b: ^Stacks) -> ^Stacks {
	b if a == nil else rev_append_stacks(a.rest, &Stacks{cards = a.cards, rest = b})
}

// How many cards a pile has, and how many a whole row has. Why3 counts them with list.Length.
pile_length :: func(cards: ^Cards) -> Nat { 0 if cards == nil else 1 + pile_length(cards.under) }
count_cards :: func(stacks: ^Stacks) -> Nat { 0 if stacks == nil else pile_length(stacks.cards) + count_cards(stacks.rest) }
count_piles :: func(stacks: ^Stacks) -> Nat { 0 if stacks == nil else 1 + count_piles(stacks.rest) }

// A list whose cards only go up: the cards of a pile read from the top down.
increasing :: pred(cards: ^Cards) -> bool {
	cards == nil || (cards.under == nil || cards.card < cards.under.card) && increasing(cards.under)
}

// `sub` is `cards` with some of the cards left out: Why3's subsequence, with its numbered map read as a list.
subsequence :: pred(sub, cards: ^Cards) -> bool {
	true if sub == nil else cards != nil && (sub.card == cards.card && subsequence(sub.under, cards.under) || subsequence(sub, cards.under))
}

// Why3's lemma wf_rev_append_stacks: the piles of a good row, backwards in front of a good row, are a good row.
wf_rev_append :: lemma(a, b: ^Stacks) { requires wf_stacks(a) && wf_stacks(b) ensures wf_stacks(rev_append_stacks(a, b)) }
*/

/* @Verif
requires wf_stacks(a) && wf_stacks(b)
ensures wf_stacks(result)
ensures result == rev_append_stacks(a, b)
ensures count_cards(result) == count_cards(a) + count_cards(b)
decreases a
*/
rev_append :: proc(a, b: ^Stacks) -> (result: ^Stacks) {
	if a == nil do return b
	return rev_append(a.rest, new_clone(Stacks{cards = a.cards, rest = b}))
}

/* @Verif
requires wf_stacks(stacks) && wf_stacks(acc)
ensures wf_stacks(result)
ensures count_cards(result) == count_cards(stacks) + count_cards(acc) + 1
decreases stacks
*/
push_card :: proc(c: int, stacks, acc: ^Stacks) -> (result: ^Stacks) {
	if stacks == nil {
		// No pile took the card: it starts a new pile, after the piles kept in `acc`.
		// Why3: rev_append (Cons (Cons c Nil) acc) Nil
		return rev_append(new_clone(Stacks{cards = new_clone(Cards{card = c, under = nil}), rest = acc}), nil)
	}
	stack := stacks.cards
	if stack == nil {
		// Why3: | Nil -> absurd, because `wf_stacks stacks`
		return nil
	}
	if c <= stack.card {
		// The leftmost pile whose top card is no less than the card takes it.
		// Why3: rev_append (Cons (Cons c stack) acc) remaining_stacks
		return rev_append(new_clone(Stacks{cards = new_clone(Cards{card = c, under = stack}), rest = acc}), stacks.rest)
	}
	// Not this pile: try the next one, keeping this one in `acc`.
	// Why3: push_card c remaining_stacks (Cons stack acc)
	return push_card(c, stacks.rest, new_clone(Stacks{cards = stack, rest = acc}))
}

/* @Verif
requires wf_stacks(stacks)
ensures wf_stacks(result)
ensures count_cards(result) == count_cards(stacks) + pile_length(input)
decreases input
*/
play_cards :: proc(input: ^Cards, stacks: ^Stacks) -> (result: ^Stacks) {
	if input == nil do return stacks
	// Why3: let stacks' = push_card c stacks Nil in play_cards rem stacks'
	return play_cards(input.under, push_card(input.card, stacks, nil))
}

/* @Verif
ensures wf_stacks(result)
ensures count_cards(result) == pile_length(input)
// There is an increasing subsequence as long as the row has piles.
ensures exists s: ^Cards :: increasing(s) && subsequence(s, input) && pile_length(s) == count_piles(result)
// And no increasing subsequence is longer: the row is as short as it can be.
ensures forall s: ^Cards :: increasing(s) && subsequence(s, input) ==> pile_length(s) <= count_piles(result)
*/
play_game :: proc(input: ^Cards) -> (result: ^Stacks) {
	return play_cards(input, nil)
}
