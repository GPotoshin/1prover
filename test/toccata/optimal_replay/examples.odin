package optimal_replay

import "core:fmt"

// odin run test/toccata/optimal_replay

// The distances straight from the definition: every point can be reached from the range before it, so the shortest way to
// i is one more than the shortest way to the best of f(i)..i-1.
distances_by_hand :: proc(n: int, f: []int) -> []int {
	d := make([]int, n)
	for i in 1..<n {
		best := d[f[i]]
		for j in f[i] + 1..<i do best = min(best, d[j])
		d[i] = 1 + best
	}
	return d
}

main :: proc() {
	cases := [][]int{
		{0},
		{0, 0},
		{0, 0, 0, 1, 1, 3, 2, 5},
		{0, 0, 1, 2, 3, 4, 5, 6},
		{0, 0, 0, 0, 0, 0, 0, 0},
	}
	for f in cases {
		// Every f(i) is in 0..<i, as the clauses require.
		for i in 1..<len(f) do assert(0 <= f[i] && f[i] < i)
		want := distances_by_hand(len(f), f)
		defer delete(want)
		assert(replay(len(f), f) == want[len(f) - 1])
		g := make([]int, len(f))
		defer delete(g)
		d := make([]int, len(f))
		defer delete(d)
		distance_all(len(f), f, g, d)
		for k in 0..<len(f) do assert(d[k] == want[k])
		// The predecessors walk back to 0 in exactly d steps.
		for k in 1..<len(f) {
			j, steps := k, 0
			for j != 0 {
				j = g[j]
				steps += 1
			}
			assert(steps == d[k])
		}
	}
	f := []int{0, 0, 1, 1, 2, 2, 3, 4, 4, 5}
	want := distances_by_hand(len(f), f)
	fmt.println(replay(len(f), f), want[len(f) - 1])
	assert(replay(len(f), f) == want[len(f) - 1])
}
