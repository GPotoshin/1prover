package warshall_algorithm

/*
Warshall's transitive closure, from the Toccata gallery (Why3), module WarshallAlgorithm.

https://toccata.gitlabpages.inria.fr/toccata/gallery/warshall_algorithm.en.html

`t` starts as a copy of the adjacency matrix `m` and, after the three nested loops, holds the reachability of the graph:
`t[x][y]` is true exactly when there is a path from x to y. Why3 says it with the inductive predicate

	inductive path (matrix bool) int int int =
	| Path_empty: m.elts i j -> path m i j k
	| Path_cons: 0 <= x < k -> path m i x k -> path m x j k -> path m i j k

"Why3's `matrix` is `{ rows; columns; elts }` with elts a single array", so the port keeps the same shape: one flat
`[]bool` and the dimension `n`, and reads `elts[i * n + j]` where Why3 writes `matrix i j`.

The inductive is written as a recursive predicate on the bound k instead, which is the Floyd-Warshall recurrence: a path
whose inner vertices are all below k either avoids k - 1 or goes through it. It is the same relation as Why3's, and the
recursion decreases in k.
*/

/* @Verif
// There is a path from i to j in the graph m (an n by n matrix) whose inner vertices are all below k.
path :: pred(m: []bool, n, i, j, k: Zahl) -> bool {
	decreases k
	0 <= i && i < n && 0 <= j && j < n && 0 <= k && k <= n &&
	(m[i * n + j] ||
		(0 < k && (path(m, n, i, j, k - 1) ||
			(path(m, n, i, k - 1, k - 1) && path(m, n, k - 1, j, k - 1)))))
}
*/

// Why3's `let transitive_closure (m: matrix bool) : matrix bool` hands back a new matrix; here `t` is a copy of `m`
// that the procedure turns into the closure in place, and m is only read.
/* @Verif
requires 0 < n && n <= max(int) / n
requires len(m) == n * n && len(t) == n * n
requires is_disjoint(m, t)
ensures forall x in 0..<n, y in 0..<n :: path(m, n, x, y, n) ==> t[x * n + y]
ensures forall x in 0..<n, y in 0..<n :: t[x * n + y] ==> path(m, n, x, y, n)
*/
transitive_closure :: proc(m: []bool, t: []bool, n: int) {
	copy(t, m)
	/* @Verif
	invariant forall x in 0..<n, y in 0..<n :: t[x * n + y] == path(m, n, x, y, k)
	*/
	for k in 0..<n {
		/* @Verif
		invariant forall x in 0..<n, y in 0..<n ::
			t[x * n + y] == (path(m, n, x, y, k + 1) if x < i else path(m, n, x, y, k))
		*/
		for i in 0..<n {
			/* @Verif
			invariant forall x in 0..<n, y in 0..<n ::
				t[x * n + y] == (path(m, n, x, y, k + 1) if x < i || (x == i && y < j) else path(m, n, x, y, k))
			*/
			for j in 0..<n {
				t[i * n + j] = t[i * n + j] || (t[i * n + k] && t[k * n + j])
			}
		}
	}
}
