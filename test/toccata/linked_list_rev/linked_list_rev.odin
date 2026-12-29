package linked_list_rev

// In-place linked-list reversal (Why3 gallery, examples/linked_list_rev.mlw). The original walks a heap of locations:
// `type loc`, `val constant null`, a `map loc loc` for the next pointers, and `acc`/`upd` to read and write one of them,
// with `list_seg p next lM null` as the inductive predicate that says the segment from p follows next to null.
//
// Odin has the same three things in one array: a location is an index, null is -1, and next[p] is the follower of p, so
// next is exactly the map loc loc of the original. The code of app and in_place_reverse is the original's, with acc and
// upd written as next[p].
//
// The ghost map enumerates the locations in traversal order. Distinct indices
// rule out cycles and, for app, sharing between the two input lists.

/* @Verif
ghost nodes: map[int]Zahl
ghost n: Nat
ghost cut: Nat

locations :: pred(next: []int, nodes: map[int]Zahl, n: Zahl) -> bool {
	nodes[n] == -1 &&
	(forall i in 0..<n :: 0 <= nodes[i] && nodes[i] < len(next)) &&
	(forall i in 0..<n, j in 0..<n :: nodes[i] == nodes[j] ==> i == j)
}
*/

/* @Verif
requires locations(next, nodes, n) && cut <= n
requires l1 == (-1 if cut == 0 else nodes[0]) && l2 == nodes[cut]
requires forall i in 0..<n :: next[nodes[i]] == (-1 if i + 1 == cut else nodes[i + 1])
ensures result == nodes[0]
ensures forall i in 0..<n :: next[nodes[i]] == nodes[i + 1]
ensures forall j in 0..<len(next) :: cut == 0 || j != nodes[cut - 1] ==> next[j] == old(next[j])
*/
app :: proc(next: []int, l1, l2: int) -> int {
	if l1 == -1 do return l2
	p := l1
	// @Verif ghost k := Zahl(0)
	// Why3: while not (eq_loc (acc next !p) null) do p := acc next !p
	/* @Verif
	invariant 0 <= k && k < cut && p == nodes[k]
	decreases cut - k
	*/
	for next[p] != -1 {
		p = next[p]
		// @Verif ghost k += 1
	}
	// Why3: upd next !p l2
	next[p] = l2
	return l1
}

/* @Verif
requires locations(next, nodes, n) && l == nodes[0]
requires forall i in 0..<n :: next[nodes[i]] == nodes[i + 1]
ensures result == (-1 if n == 0 else nodes[n - 1])
ensures forall i in 0..<n :: next[nodes[i]] == (-1 if i == 0 else nodes[i - 1])
ensures forall j in 0..<len(next) :: (forall i in 0..<n :: j != nodes[i]) ==> next[j] == old(next[j])
*/
in_place_reverse :: proc(next: []int, l: int) -> int {
	p := l
	r := -1 // null
	// @Verif ghost k := Zahl(0)
	/* @Verif
	invariant 0 <= k && k <= n && p == nodes[k]
	invariant r == (-1 if k == 0 else nodes[k - 1])
	invariant forall i in 0..<n :: next[nodes[i]] == (nodes[i + 1] if k <= i else (-1 if i == 0 else nodes[i - 1]))
	invariant forall j in 0..<len(next) :: (forall i in 0..<k :: j != nodes[i]) ==> next[j] == old(next[j])
	decreases n - k
	*/
	for p != -1 {
		following := next[p]
		// Why3: upd next !p !r; r := !p; p := n
		next[p] = r
		r = p
		p = following
		// @Verif ghost k += 1
	}
	return r
}
