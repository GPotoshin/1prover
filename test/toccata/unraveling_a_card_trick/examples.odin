package unraveling_a_card_trick

import "core:fmt"

// odin run test/toccata/unraveling_a_card_trick
//
// n = 2 blocks of m = 3 cards: the deck 0 1 2 0 1 2, cut after two cards and riffled back together.
main :: proc() {
	n, m := 2, 3
	deck := deck_of([]int{0, 1, 2, 0, 1, 2})
	got := card_trick(deck, 2, n, m)
	shown := show(got, n * m)
	fmt.println("after the cut and the shuffle:", shown)
	assert(shown[0] == 0 && shown[1] == 1 && shown[2] == 2)
	assert(shown[3] == 1 && shown[4] == 0 && shown[5] == 2)
	// every block is a permutation of 0, 1, 2, which is `suit_sorted` of the original
	assert(block_is_a_permutation(shown[:], n, m))

	// the deck is restored in its blocks whatever the cut: 0, 1, 2 in each of them
	for cut in 0 ..= n * m {
		out := show(card_trick(deck_of([]int{0, 1, 2, 0, 1, 2}), cut, n, m), n * m)
		assert(block_is_a_permutation(out[:], n, m), "cut ")
	}

	// and with three blocks of two, which is the same trick with m = 2
	three := show(card_trick(deck_of([]int{0, 1, 0, 1, 0, 1}), 3, 3, 2), 6)
	assert(block_is_a_permutation(three[:], 3, 2))
}

// show walks the deck into a fixed array, so that == is available on it.
show :: proc(l: ^Deck, n: int) -> [8]int {
	got: [8]int
	i := 0
	for at := l; at != nil && i < 8; at = at.next {
		got[i] = at.value
		i += 1
	}
	return got
}

// block_is_a_permutation is `suit_sorted`: every block of m has each of 0 .. m-1 once.
block_is_a_permutation :: proc(a: []int, n, m: int) -> bool {
	if len(a) < n * m do return false
	for i in 0 ..< n {
		for j in 0 ..< m {
			seen := 0
			for k in 0 ..< m {
				if a[i * m + k] == j do seen += 1
			}
			if seen != 1 do return false
		}
	}
	return true
}
