package patience

import "core:fmt"

// odin run test/toccata/patience
main :: proc() {
	// The list of the problem description: 9, 7, 10, 9, 5, 4 and 10.
	stacks := play_game(of_slice([]int{9, 7, 10, 9, 5, 4, 10}))
	print_row(stacks)
	// 9 and then 7 on the first pile, 10 and then 9 on the second, and the last 10 opens a third.
	// Read from the top down the first pile is 4, 5, 7, 9, so every pile counts upwards.
	assert(pile_count(stacks) == 3)
	assert(piles_are(stacks, []int{4, 2, 1}, []int{4, 5, 7, 9, 9, 10, 10}))
	// The longest increasing subsequence is 7, 9, 10: as many cards as the row has piles.
	assert(lis_length([]int{9, 7, 10, 9, 5, 4, 10}) == 3)

	// Nothing to play.
	assert(play_game(nil) == nil)

	// One card is one pile, and cards that only go up each open their own pile.
	assert(piles_are(play_game(of_slice([]int{7})), []int{1}, []int{7}))
	assert(piles_are(play_game(of_slice([]int{1, 2, 3})), []int{1, 1, 1}, []int{1, 2, 3}))

	// Cards that only go down all stay on the first pile, the newest on top.
	assert(piles_are(play_game(of_slice([]int{5, 4, 3, 2, 1})), []int{5}, []int{1, 2, 3, 4, 5}))

	// Equal cards share a pile too: the row counts strictly increasing subsequences.
	assert(piles_are(play_game(of_slice([]int{3, 3, 3})), []int{3}, []int{3, 3, 3}))

	// Every pile counts upwards, and the row is as long as the longest increasing subsequence.
	lists := [][]int{
		{9, 7, 10, 9, 5, 4, 10},
		{1, 2, 3, 4, 5},
		{5, 4, 3, 2, 1},
		{2, 1, 3, 1, 4, 1, 5},
		{10, 9, 2, 5, 3, 7, 101, 18},
		{0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15},
	}
	for cards in lists {
		row := play_game(of_slice(cards))
		assert(pile_count(row) == lis_length(cards))
		for p := row; p != nil; p = p.rest {
			assert(is_increasing_pile(p.cards))
		}
	}
	fmt.println("patience: all good")
}

// The whole row, one pile per line, top card first.
print_row :: proc(stacks: ^Stacks) {
	for p := stacks; p != nil; p = p.rest {
		buf: [16]int
		n := pile_to_slice(p.cards, buf[:])
		fmt.println(buf[:n])
	}
}

// How large each pile from the left is, and the cards of those piles one after the other.
piles_are :: proc(stacks: ^Stacks, sizes: []int, cards: []int) -> bool {
	i, at := 0, 0
	for p := stacks; p != nil; p = p.rest {
		buf: [16]int
		n := pile_to_slice(p.cards, buf[:])
		if i >= len(sizes) || n != sizes[i] do return false
		for k in 0..<n {
			if at + k >= len(cards) || buf[k] != cards[at + k] do return false
		}
		at += n
		i += 1
	}
	return i == len(sizes) && at == len(cards)
}

is_increasing_pile :: proc(cards: ^Cards) -> bool {
	for c := cards; c != nil && c.under != nil; c = c.under {
		if c.card > c.under.card do return false
	}
	return true
}

pile_count :: proc(stacks: ^Stacks) -> int {
	n := 0
	for p := stacks; p != nil; p = p.rest do n += 1
	return n
}

// The longest strictly increasing subsequence, by the plain quadratic walk.
lis_length :: proc(cards: []int) -> int {
	longest := 0
	best := make([]int, len(cards))
	defer delete(best)
	for j in 0..<len(cards) {
		best[j] = 1
		for i in 0..<j {
			if cards[i] < cards[j] && best[i] + 1 > best[j] do best[j] = best[i] + 1
		}
		if best[j] > longest do longest = best[j]
	}
	return longest
}

// The card list of a slice, first card on top.
of_slice :: proc(cards: []int) -> ^Cards {
	top: ^Cards = nil
	for i := len(cards) - 1; i >= 0; i -= 1 {
		top = new_clone(Cards{card = cards[i], under = top})
	}
	return top
}

pile_to_slice :: proc(cards: ^Cards, out: []int) -> int {
	i := 0
	for c := cards; c != nil; c = c.under {
		out[i] = c.card
		i += 1
	}
	return i
}
