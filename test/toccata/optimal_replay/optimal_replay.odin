package optimal_replay

// Filling in the shortest way to each point, when a point can be reached from a range of the points before it.
//
// The problem, from Ernie Cohen by way of Jean-Christophe Filliatre: n > 0 and a function f with 0 <= f(i) < i for every i
// in 1..n-1 are given. Every i is reachable in one step from anything in f(i)..i-1. The distances from 0 to everywhere,
// and a predecessor for each point, are computed while looking at every point only once.
//
// Why3 has f as an abstract function and n as an abstract constant; here f is a slice of the predecessors and n is its
// length.

/* @Verif
// There is a path from 0 to i of length d.
reaches :: pred(f: []int, d: Zahl, i: Zahl) -> bool {
	(d == 0 && i == 0) || (0 < d && exists j in f[i]..<i :: reaches(f, d - 1, j))
}

// And no shorter one.
distance :: pred(f: []int, d: Zahl, i: Zahl) -> bool {
	reaches(f, d, i) && forall other: Zahl :: reaches(f, other, i) ==> d <= other
}
*/

/* @Verif
requires n > 0 && n <= max(int) / 4 && len(f) == n && len(g) == n && len(d) == n
requires forall k in 1..<n :: 0 <= f[k] && f[k] < k
requires is_disjoint(f, g) && is_disjoint(f, d) && is_disjoint(g, d)
requires forall k in 0..<n :: g[k] == 0 && d[k] == 0
ensures forall k in 0..<n :: distance(f, d[k], k)
ensures d[0] == 0 && g[0] == -1
ensures forall k in 1..<n :: f[k] <= g[k] && g[k] < k && d[k] == d[g[k]] + 1
*/
distance_all :: proc(n: int, f: []int, g, d: []int) {
	g[0] = -1
	count := 0
	/* @Verif
	invariant d[0] == 0 && g[0] == -1
	invariant count + d[i - 1] <= i - 1
	invariant forall k in 1..<i :: g[g[k]] < f[k] && f[k] <= g[k] && g[k] < k && 0 < d[k] && d[k] == d[g[k]] + 1
	invariant forall k in 1..<i, other in g[k] + 1..<k :: d[g[k]] < d[other]
	invariant forall k in 0..<i :: distance(f, d[k], k)
	*/
	for i := 1; i < n; i += 1 {
		j := i - 1
		/* @Verif
		invariant f[i] <= j && j < i && count + d[j] <= i - 1
		invariant forall k in j + 1..<i :: d[j] < d[k]
		decreases j
		*/
		for g[j] >= f[i] {
			count += 1
			j = g[j]
		}
		d[i] = 1 + d[j]
		g[i] = j
	}
	// One step for every point at most: the work is O(n). The optimality of the distances is in the ensures above, at the
	// place where Why3 has an assert for it.
	assert(count < n)
}

// The distance to the last point, which is what the caller of this usually wants, and its predecessors by the way.

/* @Verif
requires n > 0 && n <= max(int) / 4 && len(f) == n
requires forall k in 1..<n :: 0 <= f[k] && f[k] < k
ensures result >= 0 && distance(f, result, n - 1)
*/
replay :: proc(n: int, f: []int) -> int {
	g := make([]int, n)
	defer delete(g)
	d := make([]int, n)
	defer delete(d)
	distance_all(n, f, g, d)
	return d[n - 1]
}
