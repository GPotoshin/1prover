package topological_sorting

// Topological sorting by depth-first search (Why3 gallery, examples/topological_sorting.mlw, modules Graph and Static).
//
// Why3 keeps the graph abstract, with a set of vertices and a set of edges, and a map from vertices to their place in the
// sort (a negative place meaning "not yet"). The port keeps the graph as its edges, both ends inside 0..<n, and the places
// in an array where a negative number means the same. The ghost sets of the Why3 program (the vertices still to visit, the
// ones already seen) are the 'seen' array and the loop over the edges of the vertex being visited.

Edge :: struct {
	from, to: int,
}

/* @Verif
// Every edge goes between vertices of the graph
is_graph :: pred(n: Zahl, edges: []Edge) -> bool {
	forall i in 0..<len(edges) :: 0 <= edges[i].from && edges[i].from < n && 0 <= edges[i].to && edges[i].to < n
}

// partial_sort of the Why3 file: every edge whose two ends have a place goes from the smaller place to the bigger one
partial_sort :: pred(n: Zahl, edges: []Edge, m: []int) -> bool {
	forall i in 0..<len(edges) :: 0 <= m[edges[i].to] && 0 <= m[edges[i].from] ==> m[edges[i].from] < m[edges[i].to]
}

// Once a vertex has a place, all its predecessors have earlier places.
is_inv :: pred(edges: []Edge, m: []int, next: Zahl) -> bool {
	0 <= next && next <= len(m) &&
	(forall v in 0..<len(m) :: m[v] < next) &&
	(forall i in 0..<len(edges) :: m[edges[i].to] >= 0 ==>
		0 <= m[edges[i].from] && m[edges[i].from] < m[edges[i].to])
}

// Recursive calls can visit a vertex with any index. Count the unvisited
// vertices just as in the DFS example.
unseen :: func(seen: []bool, n: Zahl) -> Nat {
	0 if n <= 0 else unseen(seen, n - 1) + (0 if seen[n - 1] else 1)
}

progress :: lemma(before, now: []bool, n: Zahl) {
	requires 0 <= n && n <= len(before) && len(now) == len(before)
	requires forall k in 0..<n :: before[k] ==> now[k]
	ensures unseen(now, n) <= unseen(before, n)
	ensures forall k in 0..<n :: now[k] && !before[k] ==> unseen(now, n) < unseen(before, n)
}
*/

/* @Verif
requires is_graph(len(m), edges) && is_inv(edges, m, next) && 0 <= v && v < len(m) && len(seen) == len(m)
ensures old(m[v]) >= 0 ==> m[v] == old(m[v])
ensures ok ==> m[v] >= 0 && is_inv(edges, m, after)
ensures ok ==> forall k in 0..<len(m) :: old(m[k]) >= 0 || old(seen[k]) ==> m[k] == old(m[k])
ensures ok ==> forall k in 0..<len(m) :: old(seen[k]) ==> seen[k]
decreases unseen(seen, len(m))
*/
dfs :: proc(edges: []Edge, m: []int, v: int, next: int, seen: []bool) -> (ok: bool, after: int) {
	if m[v] >= 0 do return true, next
	if seen[v] do return false, next
	seen[v] = true
	place := next
	/* @Verif
	invariant is_inv(edges, m, place)
	invariant seen[v] && m[v] < 0
	invariant forall k in 0..<len(m) :: old(m[k]) >= 0 || old(seen[k]) ==> m[k] == old(m[k])
	invariant forall k in 0..<len(m) :: old(seen[k]) ==> seen[k]
	invariant forall j in 0..<i :: edges[j].to == v ==> m[edges[j].from] >= 0
	*/
	for i in 0..<len(edges) {
		if edges[i].to == v && m[edges[i].from] < 0 {
			// @Verif use progress(old(seen), seen, len(m))
			done, more := dfs(edges, m, edges[i].from, place, seen)
			if !done do return false, place
			place = more
		}
	}
	// A direct caller can supply a partially numbered graph with no free place.
	if place == len(m) do return false, place
	m[v] = place
	return true, place + 1
}

/* @Verif
requires is_graph(len(m), edges)
ensures result ==> partial_sort(len(m), edges, m)
ensures result ==> forall v in 0..<len(m) :: m[v] >= 0
*/
topological_sort :: proc(edges: []Edge, m: []int) -> bool {
	next := 0
	seen := make([]bool, len(m))
	defer delete(seen)
	// @Verif invariant forall j in 0..<i :: m[j] == -1
	for i in 0..<len(m) do m[i] = -1
	/* @Verif
	invariant forall x in 0..<v :: m[x] >= 0
	invariant is_inv(edges, m, next)
	*/
	for v in 0..<len(m) {
		ok, more := dfs(edges, m, v, next, seen)
		if !ok do return false
		next = more
	}
	return true
}
