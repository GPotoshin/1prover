package advent

// Everyone sits at a round table. happiness[a * GUESTS + b] is what a wins by sitting next to b. The best order wins the most.

GUESTS :: 6
Guests :: bit_set[0..<GUESTS]

/* @Verif
pair :: pred(happiness: []int, a, b: int) -> Zahl { Zahl(happiness[a * GUESTS + b]) + happiness[b * GUESTS + a] }

// Everyone in left sits down one after the other, next to the last one, and then the circle is closed.
is_seating :: pred(happiness: []int, first, previous: int, left: Guests, total: Zahl) -> bool {
	decreases card(left)
	total == pair(happiness, previous, first) if left == {} else
		exists next in 0..<GUESTS :: next in left && is_seating(happiness, first, next, left - {next}, total - pair(happiness, previous, next))
}
*/

// @Verif requires len(happiness) == GUESTS * GUESTS && 0 <= first && first < GUESTS && 0 <= previous && previous < GUESTS
// @Verif requires forall i in 0..<len(happiness) :: -(1 << 50) <= happiness[i] && happiness[i] <= 1 << 50
// @Verif ensures is_seating(happiness, first, previous, left, result) && -(1 << 51) * (card(left) + 1) <= result && result <= (1 << 51) * (card(left) + 1)
// @Verif ensures forall total: Zahl :: is_seating(happiness, first, previous, left, total) ==> total <= result
// @Verif decreases card(left)
best_seating :: proc(happiness: []int, first, previous: int, left: Guests) -> int {
	if left == {} do return happiness[previous * GUESTS + first] + happiness[first * GUESTS + previous]
	best := min(int)
	for next in 0..<GUESTS do if next in left {
		best = max(best, happiness[previous * GUESTS + next] + happiness[next * GUESTS + previous] + best_seating(happiness, first, next, left - {next}))
	}
	return best
}
