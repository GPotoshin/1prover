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

// Every place is below 'next', and only the vertices before pos have one
invariant_of :: pred(n: Zahl, edges: []Edge, m: []int, next, pos: Zahl) -> bool {
	partial_sort(n, edges, m) && 0 <= next && next <= n
	&& forall v in 0..<n :: 0 <= m[v] ==> m[v] < next
	&& forall v in 0..<pos :: m[v] >= 0
}

// inv of the Why3 file, without the sets
is_inv :: pred(edges: []Edge, m: []int, next: Zahl) -> bool {
	0 <= next && next <= len(m) && partial_sort(len(m), edges, m) && forall v in 0..<len(m) :: 0 <= m[v] ==> m[v] < next
}
*/

/* @Verif
requires is_graph(len(m), edges) && is_inv(edges, m, next) && 0 <= v && v < len(m) && len(seen) == len(m)
ensures old(m[v]) >= 0 ==> m[v] == old(m[v])
ensures result.ok ==> m[v] >= 0
decreases len(m) - v
*/
dfs :: proc(edges: []Edge, m: []int, v: int, next: int, seen: []bool) -> (ok: bool, after: int) {
	// A vertex that is still being visited: there is a cycle
	if seen[v] do return false, next
	if m[v] >= 0 do return true, next
	seen[v] = true
	place := next
	for i in 0..<len(edges) {
		if edges[i].to == v && m[edges[i].from] < 0 {
			ok, more := dfs(edges, m, edges[i].from, place, seen)
			if !ok do return false, place
			place = more
		}
	}
	m[v] = place
	place += 1
	return true, place
}

/* @Verif
requires is_graph(len(m), edges)
ensures result ==> partial_sort(len(m), edges, m)
ensures result ==> forall v in 0..<len(m) :: m[v] >= 0
*/
topological_sort :: proc(edges: []Edge, m: []int) -> bool {
	next := 0
	seen := make([]bool, len(m))
	/* @Verif
	invariant forall x in 0..<v :: m[x] >= 0
	invariant partial_sort(len(m), edges, m)
	*/
	for v in 0..<len(m) {
		ok, more := dfs(edges, m, v, next, seen)
		if !ok do return false
		next = more
	}
	return true
}
