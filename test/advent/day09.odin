package advent

// The shortest way that visits every city once. distances[a * COUNT + b] is how far it is from a to b.

COUNT :: 8
Cities :: bit_set[0..<COUNT]

/* @Verif
is_way :: pred(distances: []int, city: int, left: Cities, length: Zahl) -> bool {
	decreases card(left)
	length == 0 if left == {} else exists next in 0..<COUNT :: next in left && is_way(distances, next, left - {next}, length - distances[city * COUNT + next])
}
*/

// @Verif requires len(distances) == COUNT * COUNT && 0 <= city && city < COUNT
// @Verif requires forall i in 0..<len(distances) :: 0 <= distances[i] && distances[i] <= 1 << 50
// @Verif ensures is_way(distances, city, left, result) && 0 <= result && result <= 1 << 50 * card(left)
// @Verif ensures forall length: Zahl :: is_way(distances, city, left, length) ==> result <= length
// @Verif decreases card(left)
shortest_way :: proc(distances: []int, city: int, left: Cities) -> int {
	if left == {} do return 0
	best := max(int)
	for next in 0..<COUNT do if next in left {
		best = min(best, distances[city * COUNT + next] + shortest_way(distances, next, left - {next}))
	}
	return best
}
