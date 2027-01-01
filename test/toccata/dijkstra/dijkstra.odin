package dijkstra

Edge :: struct { from, to, weight: int }

FAR :: max(int) // the distance of what isn't reached
MOST :: 1 << 20

/* @Verif
path :: pred(e: []Edge, a, b: int, w: Zahl) -> bool {
	a == b && w == 0 || exists i in 0..<len(e) :: e[i].to == b && path(e, a, e[i].from, w - e[i].weight)
}
is_graph :: pred(e: []Edge, n: int) -> bool { forall x in e :: 0 <= x.from && x.from < n && 0 <= x.to && x.to < n && 0 <= x.weight && x.weight < MOST }
left :: func(done: []bool, n: int) -> Nat { 0 if n <= 0 else left(done, n - 1) + (0 if done[n - 1] else 1) }

none_is_nearer :: pred(e: []Edge, s, v: int, m: Zahl) -> bool { forall w: Zahl :: path(e, s, v, w) ==> m <= w }
is_relaxed :: pred(x: Edge, d: []int) -> bool { d[x.to] != FAR && d[x.to] <= d[x.from] + Zahl(x.weight) }

at_most_one_each :: lemma(done: []bool, n: Nat) { ensures left(done, n) <= n }

// A path leaves the vertices that are done somewhere, and what is there has at least the distance m.
not_nearer :: lemma(e: []Edge, n, s: int, d: []int, done: []bool, m: Zahl, v: int, w: Zahl) {
	requires is_graph(e, n) && 0 <= s && s < n && d[s] != FAR && d[s] <= 0 && path(e, s, v, w) && !done[v]
	requires forall u in 0..<n :: done[u] ==> none_is_nearer(e, s, u, d[u])
	requires forall x in e :: done[x.from] ==> is_relaxed(x, d)
	requires forall u in 0..<n :: !done[u] && d[u] != FAR ==> m <= d[u]
	ensures m <= w
}
*/

// @Verif requires len(d) == len(done)
// @Verif ensures u == -1 && (forall v in 0..<len(d) :: done[v] || d[v] == FAR) || 0 <= u && u < len(d) && !done[u] && d[u] != FAR && forall v in 0..<len(d) :: done[v] || d[u] <= d[v]
nearest :: proc(d: []int, done: []bool) -> (u: int) {
	u = -1
	for x, v in d do if !done[v] && x != FAR && (u < 0 || x < d[u]) do u = v
	return
}

/* @Verif
// What the loops know: the distances that were found, and that they are the smallest ones for everything that is done.
is_found :: pred(e: []Edge, n, s: int, d: []int, done: []bool) -> bool {
	d[s] == 0 &&
	(forall v in 0..<n :: d[v] != FAR ==> path(e, s, v, d[v]) && 0 <= d[v] && d[v] <= MOST * (n - left(done, n))) &&
	forall v in 0..<n :: done[v] ==> d[v] != FAR && none_is_nearer(e, s, v, d[v])
}
*/

// @Verif requires is_graph(e, n) && 0 <= s && s < n && n < MOST
// @Verif ensures len(d) == n && forall v in 0..<n :: none_is_nearer(e, s, v, d[v]) && path(e, s, v, d[v]) || d[v] == FAR && forall w: Zahl :: !path(e, s, v, w)
dijkstra :: proc(e: []Edge, n, s: int) -> (d: []int) {
	d = make([]int, n)
	for &x in d do x = FAR
	d[s] = 0
	done := make([]bool, n)
	// @Verif invariant is_found(e, n, s, d, done) && forall x in e :: done[x.from] ==> is_relaxed(x, d)
	// @Verif decreases left(done, n)
	for {
		u := nearest(d, done)
		// @Verif use forall v in 0..<n, w: Zahl :: not_nearer(e, n, s, d, done, w + 1 if u < 0 else d[u], v, w)
		if u < 0 do break
		done[u] = true
		// @Verif invariant d[u] <= MOST * (n - left(done, n) - 1)
		// @Verif invariant forall j in 0..<len(e) :: done[e[j].from] && (e[j].from != u || j < i) ==> is_relaxed(e[j], d)
		for x, i in e do if x.from == u {
			// @Verif assert path(e, s, x.to, d[u] + Zahl(x.weight))
			if !done[x.to] do d[x.to] = min(d[x.to], d[u] + x.weight)
		}
	}
	return
}
