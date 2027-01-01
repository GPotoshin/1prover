package bellman_ford

Edge :: struct { from, to, weight: int }

FAR :: max(int) // the distance of what can't be reached
MOST :: 1 << 20

/* @Verif
// There is a path from a to b that weighs w. It is an edge after a shorter one.
path :: pred(e: []Edge, a, b: int, w: Zahl) -> bool {
	a == b && w == 0 || exists i in 0..<len(e) :: e[i].to == b && path(e, a, e[i].from, w - e[i].weight)
}
has_negative_cycle :: pred(e: []Edge, s: int) -> bool { exists v: int, w, c: Zahl :: path(e, s, v, w) && path(e, v, v, c) && c < 0 }

// The same with k edges
walk :: pred(e: []Edge, a, b: int, w: Zahl, k: Nat) -> bool {
	a == b && w == 0 if k == 0 else exists i in 0..<len(e) :: e[i].to == b && walk(e, a, e[i].from, w - e[i].weight, k - 1)
}

// One that never leaves the vertices that are gone, from its beginning
inside :: pred(e: []Edge, gone: []bool, a, b: int, w: Zahl) -> bool {
	a == b && w == 0 || exists i in 0..<len(e) :: e[i].from == a && !gone[a] && inside(e, gone, e[i].to, b, w - e[i].weight)
}
left :: func(gone: []bool, n: int) -> Nat { 0 if n <= 0 else left(gone, n - 1) + (0 if gone[n - 1] else 1) }

is_graph :: pred(e: []Edge, n: int) -> bool { forall i in 0..<len(e) :: 0 <= e[i].from && e[i].from < n && 0 <= e[i].to && e[i].to < n }

joined :: lemma(e: []Edge, a, b, c: int, v, w: Zahl) {
	requires path(e, a, b, v) && path(e, b, c, w)
	ensures path(e, a, c, v + w)
}

one_before :: lemma(e: []Edge, i, b: int, w: Zahl, k: Nat) {
	requires 0 <= i && i < len(e) && walk(e, e[i].to, b, w, k)
	ensures walk(e, e[i].from, b, w + e[i].weight, k + 1)
}

edge_before :: lemma(e: []Edge, i, b: int, w: Zahl) {
	requires 0 <= i && i < len(e) && path(e, e[i].to, b, w)
	ensures path(e, e[i].from, b, w + e[i].weight)
}

one_after :: lemma(e: []Edge, gone: []bool, a, i: int, w: Zahl) {
	requires 0 <= i && i < len(e) && inside(e, gone, a, e[i].from, w) && !gone[e[i].from]
	ensures inside(e, gone, a, e[i].to, w + e[i].weight)
}

path_is_inside :: lemma(e: []Edge, gone: []bool, a, b: int, w: Zahl) {
	requires path(e, a, b, w) && forall v: int :: !gone[v]
	ensures inside(e, gone, a, b, w)
}

inside_is_path :: lemma(e: []Edge, gone: []bool, a, b: int, w: Zahl) {
	requires inside(e, gone, a, b, w)
	ensures path(e, a, b, w)
}

// A path that leaves x has a last time when it does: a path to x, an edge, and then a path that never leaves x.
last_time :: lemma(e: []Edge, gone: []bool, a, b, x: int, w: Zahl) {
	requires inside(e, gone, a, b, w)
	ensures inside(e, gone[x := true], a, b, w) || exists i in 0..<len(e), v: Zahl :: e[i].from == x && path(e, a, x, v) && inside(e, gone[x := true], e[i].to, b, w - v - e[i].weight)
	assert forall i in 0..<len(e), v: Zahl :: e[i].from == a && path(e, e[i].to, x, v) ==> path(e, a, x, v + e[i].weight)
}

// There is a walk with less than m edges that weighs at most w.
is_short :: pred(e: []Edge, a, b: int, w: Zahl, m: Nat) -> bool { exists k: Nat, v: Zahl :: k < m && v <= w && walk(e, a, b, v, k) }

// An edge and a short path after it are a short path, and the way back to a before that is no gain without a negative cycle.
edge_and_walk :: lemma(e: []Edge, gone: []bool, n, s, a, b, i: int, u, v, w: Zahl) {
	requires !has_negative_cycle(e, s) && path(e, s, a, u) && path(e, a, a, v) && 0 <= i && i < len(e) && e[i].from == a && 0 <= a && a < n && !gone[a]
	requires is_short(e, e[i].to, b, w - v - e[i].weight, left(gone[a := true], n))
	ensures is_short(e, a, b, w, left(gone, n))
	assert v >= 0 && left(gone[a := true], n) == left(gone, n) - 1
	use forall k: Nat, x: Zahl :: one_before(e, i, b, x, k)
}

// Without a negative cycle a path never needs more edges than there are other vertices, because it doesn't have to be anywhere twice.
shorter :: lemma(e: []Edge, gone: []bool, n, s, a, b: int, u, w: Zahl) {
	requires is_graph(e, n) && !has_negative_cycle(e, s) && path(e, s, a, u) && 0 <= a && a < n && 0 <= b && b < n && !gone[b] && inside(e, gone, a, b, w)
	ensures is_short(e, a, b, w, left(gone, n))
	decreases left(gone, n)
	use inside_is_path(e, gone, a, b, w)
	assert !gone[a] && left(gone[a := true], n) == left(gone, n) - 1
	assert a == b ==> w >= 0 && walk(e, a, b, 0, 0) && is_short(e, a, b, w, left(gone, n))
	use last_time(e, gone, a, b, a, w)
	assert forall i in 0..<len(e), v: Zahl :: e[i].from == a && path(e, a, a, v) ==> path(e, s, e[i].to, u + v + e[i].weight)
	use forall i in 0..<len(e), v: Zahl :: shorter(e, gone[a := true], n, s, e[i].to, b, u + v + e[i].weight, w - v - e[i].weight)
	use forall i in 0..<len(e), v: Zahl :: edge_and_walk(e, gone, n, s, a, b, i, u, v, w)
}

all_left :: lemma(gone: []bool, n: int) { requires 0 <= n && forall v in 0..<n :: !gone[v] ensures left(gone, n) == n }

not_too_long :: lemma(e: []Edge, n, s, b: int, w: Zahl) {
	requires is_graph(e, n) && !has_negative_cycle(e, s) && path(e, s, b, w) && 0 <= s && s < n && 0 <= b && b < n
	ensures is_short(e, s, b, w, n)
	use path_is_inside(e, nil, s, b, w)
	use all_left(nil, n)
	use shorter(e, nil, n, s, s, b, 0, w)
}

// d[v] is at most the weight of every path with at most k edges
is_known :: pred(e: []Edge, n, s: int, d: []int, k: int) -> bool {
	forall v in 0..<n, w: Zahl, j: Nat :: j <= k && walk(e, s, v, w, j) ==> d[v] != FAR && d[v] <= w
}
is_reached :: pred(e: []Edge, n, s: int, d: []int) -> bool { forall v in 0..<n :: d[v] != FAR ==> path(e, s, v, d[v]) }
is_relaxed :: pred(e: []Edge, before, d: []int, i: int) -> bool { before[e[i].from] != FAR ==> d[e[i].to] != FAR && d[e[i].to] <= before[e[i].from] + Zahl(e[i].weight) }

one_more_round :: lemma(e: []Edge, n, s: int, before, d: []int, k: int) {
	requires is_graph(e, n) && is_known(e, n, s, before, k) && 0 <= k && 0 <= s && s < n
	requires forall v in 0..<n :: before[v] != FAR ==> d[v] != FAR && d[v] <= before[v]
	requires forall i in 0..<len(e) :: is_relaxed(e, before, d, i)
	ensures is_known(e, n, s, d, k + 1)
}

no_path_is_shorter :: lemma(e: []Edge, n, s: int, d: []int, v: int, w: Zahl) {
	requires is_graph(e, n) && 0 <= s && s < n && d[s] <= 0 && path(e, s, v, w)
	requires forall i in 0..<len(e) :: is_relaxed(e, d, d, i)
	ensures d[v] != FAR && d[v] <= w
}
*/

/* @Verif
requires is_graph(e, n) && 0 <= s && s < n && n < MOST && len(e) < MOST
requires forall i in 0..<len(e) :: -MOST < e[i].weight && e[i].weight < MOST
ensures len(d) == n
ensures ok ==> forall v in 0..<n :: (d[v] != FAR ==> path(e, s, v, d[v])) && forall w: Zahl :: path(e, s, v, w) ==> d[v] != FAR && d[v] <= w
ensures !ok ==> has_negative_cycle(e, s)
*/
bellman_ford :: proc(e: []Edge, n, s: int) -> (d: []int, ok: bool) {
	d = make([]int, n)
	for &x in d do x = FAR
	d[s] = 0
	// @Verif invariant is_reached(e, n, s, d) && is_known(e, n, s, d, round - 1) && d[s] <= 0
	// @Verif invariant forall v in 0..<n :: d[v] != FAR ==> abs(Zahl(d[v])) <= MOST * MOST * round
	for round in 1..<n {
		// @Verif label start
		// @Verif invariant is_reached(e, n, s, d)
		// @Verif invariant forall v in 0..<n :: d[v] != FAR ==> abs(Zahl(d[v])) <= MOST * (MOST * round + i)
		// @Verif invariant forall v in 0..<n :: at(d, start)[v] != FAR ==> d[v] != FAR && d[v] <= at(d, start)[v]
		// @Verif invariant forall j in 0..<i :: is_relaxed(e, at(d, start), d, j)
		for edge, i in e {
			if d[edge.from] != FAR do d[edge.to] = min(d[edge.to], d[edge.from] + edge.weight)
		}
	}
	// @Verif invariant forall j in 0..<i :: is_relaxed(e, d, d, j)
	for edge, i in e do if d[edge.from] != FAR && d[edge.from] + edge.weight < d[edge.to] {
		// @Verif use not_too_long(e, n, s, edge.to, d[edge.from] + Zahl(edge.weight))
		return d, false
	}
	// @Verif use forall v in 0..<n, w: Zahl :: no_path_is_shorter(e, n, s, d, v, w)
	return d, true
}
