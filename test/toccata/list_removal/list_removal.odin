package list_removal

// Removing an element from a singly-linked list (Why3 gallery, examples/list_removal.mlw). The Why3 programs keep the list in
// a heap map from location to location (`mem[x]` is the successor of x) and write it with `set`; here the same list is a
// chain of nodes and `next` is the successor. The head can be the entry itself, so `remove` hands back the new head, which
// is how one writes it without a pointer to a pointer.

Node :: struct {
	value: int,
	next:  ^Node,
}

/* @Verif
length :: pred(l: ^Node) -> Nat { 0 if l == nil else 1 + length(l.next) }
contains :: pred(l: ^Node, e: ^Node) -> bool { l != nil && (l == e || contains(l.next, e)) }
*/

// Code 1 of the original: walk with a `prev` and a `curr` until `curr` is the entry.
/* @Verif
requires contains(head, entry)
ensures !contains(result, entry)
ensures length(result) == length(head) - 1
decreases length(head)
*/
remove1 :: proc(head, entry: ^Node) -> ^Node {
	if head == entry do return head.next
	prev := head
	curr := head.next
	/* @Verif
	invariant length(curr) + 1 < length(head)
	invariant contains(curr, entry)
	decreases length(curr)
	*/
	for curr != entry {
		prev = curr
		curr = curr.next
	}
	prev.next = curr.next
	return head
}

// Code 2 of the original: keep the index itself, so nothing has to be remembered but it.
/* @Verif
requires contains(head, entry) && head != entry
ensures !contains(result, entry)
ensures length(result) == length(head) - 1
decreases length(head)
*/
remove2 :: proc(head, entry: ^Node) -> ^Node {
	ind := head
	/* @Verif
	invariant contains(ind, entry) && ind != entry
	invariant length(ind) < length(head)
	decreases length(ind.next)
	*/
	for ind.next != entry {
		ind = ind.next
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
