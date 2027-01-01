package nodes

// The same for nodes that are behind several pointers: a place is an address and a field.

Node :: struct {
	value: int,
	next:  ^Node `verif:"heap"`,
	children: []^Node,
}

// @Verif requires node != nil && node.next != nil
// @Verif modifies node.next
// @Verif ensures node.next == old(node.next.next)
remove_next :: proc(node: ^Node) { node.next = node.next.next }

// Two names for the same node
// @Verif requires a != nil && a == b
// @Verif modifies a.value
// @Verif ensures b.value == 3
alias :: proc(a, b: ^Node) { b.value = 3 }

// @Verif requires a != nil && a.next != nil && b != nil && b != a
// @Verif ensures b.next == old(b.next) && b.value == old(b.value)
caller :: proc(a, b: ^Node) { remove_next(a) }

// @Verif requires a != nil && 0 <= i && i < len(a.children)
// @Verif modifies a.children[i]
// @Verif ensures a.children[i] == nil
forget :: proc(a: ^Node, i: int) { a.children[i] = nil }

// @Verif requires a != nil
// @Verif modifies a.children[:]
forget_all :: proc(a: ^Node) {
	for i in 0..<len(a.children) do a.children[i] = nil
}

// @Verif requires a != nil
// @Verif ensures a.value == old(a.value)
only_children :: proc(a: ^Node) { forget_all(a) }
