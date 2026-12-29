package list_removal

// Removing an element from a singly-linked list (Why3 gallery, examples/list_removal.mlw). The Why3 programs keep the list in
// a heap map from location to location (`mem[x]` is the successor of x) and write it with `set`; here the same list is a
// chain of nodes and `next` is the successor. The head can be the entry itself, so `remove` hands back the new head, which
// is how one writes it without a pointer to a pointer.

Node :: struct {
	value: int,
	next:  ^Node `verif:"heap"`,
}

// A ghost enumeration witnesses a finite, acyclic chain. Its final
// sentinel is nil. Nodes are identified by address even with equal values.
// The postcondition gives the entire chain of n-1 nodes, with only the
// selected address omitted. No other node may change its successor.
/* @Verif
ghost nodes: map[int]^Node
ghost n: Nat
ghost cut: Nat

chain :: pred(head, entry: ^Node, nodes: map[int]^Node, n, cut: Zahl) -> bool {
	0 <= cut && cut < n && nodes[n] == nil && head == nodes[0] && entry == nodes[cut] &&
	(forall i in 0..<n :: nodes[i] != nil && nodes[i].next == nodes[i + 1]) &&
	(forall i in 0..<n, j in 0..<n :: nodes[i] == nodes[j] ==> i == j)
}
*/

// Code 1 of the original: walk with a `prev` and a `curr` until `curr` is the entry.
/* @Verif
requires chain(head, entry, nodes, n, cut)
ensures result == (nodes[1] if cut == 0 else head)
ensures forall j in 0..<n :: j != cut ==> nodes[j] != entry && nodes[j].next == (nodes[cut + 1] if j + 1 == cut else nodes[j + 1])
ensures forall v: ^Node :: v != nil && (cut == 0 || v != nodes[cut - 1]) ==> v.next == old(v.next)
*/
remove1 :: proc(head, entry: ^Node) -> ^Node {
	if head == entry do return head.next
	prev := head
	curr := head.next
	// @Verif ghost pos := Zahl(1)
	/* @Verif
	invariant 1 <= pos && pos <= cut
	invariant prev == nodes[pos - 1] && curr == nodes[pos]
	decreases cut - pos
	*/
	for curr != entry {
		prev = curr
		curr = curr.next
		// @Verif ghost pos += 1
	}
	prev.next = curr.next
	return head
}

// Code 2 of the original: keep the index itself, so nothing has to be remembered but it.
/* @Verif
requires chain(head, entry, nodes, n, cut)
requires head != entry
ensures result == (nodes[1] if cut == 0 else head)
ensures forall j in 0..<n :: j != cut ==> nodes[j] != entry && nodes[j].next == (nodes[cut + 1] if j + 1 == cut else nodes[j + 1])
ensures forall v: ^Node :: v != nil && (cut == 0 || v != nodes[cut - 1]) ==> v.next == old(v.next)
*/
remove2 :: proc(head, entry: ^Node) -> ^Node {
	ind := head
	// @Verif ghost pos := Zahl(0)
	/* @Verif
	invariant 0 <= pos && pos < cut && ind == nodes[pos]
	decreases cut - pos
	*/
	for ind.next != entry {
		ind = ind.next
		// @Verif ghost pos += 1
	}
	ind.next = entry.next
	return head
}

// The whole list, as the values it holds: what the removal is supposed to leave alone. The original says it with `list mem x
// n y`: n steps from x along the map reach y.
/* @Verif
requires l != nil
ensures result == l.value
*/
first :: proc(l: ^Node) -> int {
	return l.value
}
