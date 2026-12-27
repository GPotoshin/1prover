package advent

// How many ways are there to fill containers of these sizes with exactly so many liters?

/* @Verif
ways :: pred(sizes: []int, n, liters: int) -> Zahl {
	(1 if liters == 0 else 0) if n <= 0 else ways(sizes, n - 1, liters) + (ways(sizes, n - 1, liters - sizes[n - 1]) if sizes[n - 1] <= liters else 0)
}
ways_grow :: lemma(sizes: []int, n, m, liters: int) {
	requires n <= m
	ensures 0 <= ways(sizes, n, liters) && ways(sizes, n, liters) <= ways(sizes, m, liters)
}
*/

// ways_for[l] is the number of ways for l liters, and every container is one more round.
// @Verif requires is_disjoint(sizes, ways_for)
// @Verif requires forall i in 0..<len(sizes) :: 0 < sizes[i]
// @Verif requires forall l in 0..<len(ways_for) :: ways(sizes, len(sizes), l) <= max(int)
// @Verif ensures forall l in 0..<len(ways_for) :: ways_for[l] == ways(sizes, len(sizes), l)
count_ways :: proc(sizes, ways_for: []int) {
	// @Verif use forall n, liters: int :: ways_grow(sizes, n, len(sizes), liters)
	for _, l in ways_for do ways_for[l] = 1 if l == 0 else 0
	for size in sizes {
		// from the end, so that no container is used twice
		for l := len(ways_for) - 1; l >= size; l -= 1 do ways_for[l] += ways_for[l - size]
	}
}
