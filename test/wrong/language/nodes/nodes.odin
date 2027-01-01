package nodes

// Another node, another field, or the same words for another node than at the beginning

Node :: struct {
	value: int,
	next:  ^Node `verif:"heap"`,
	children: []^Node,
}

// @Verif requires node != nil && node.next != nil
// @Verif modifies node.next
// @Verif ensures node.next == old(node.next.next)
remove_next :: proc(node: ^Node) { node.next = node.next.next }

// @Verif requires node != nil && node.next != nil
// @Verif modifies node.next
remove_next_wrong :: proc(node: ^Node) {
	node.next.value = 1
	node.next = node.next.next
}

// The successor is the one of the beginning
// @Verif requires node != nil && node.next != nil && node.next.next != nil && node.next.next != node.next
// @Verif modifies node.next.value
moved_wrong :: proc(node: ^Node) {
	next := node.next.next
	next.value = 1
}

// @Verif requires a != nil && b != nil
// @Verif modifies a.value
alias_wrong :: proc(a, b: ^Node) { b.value = 3 }

// @Verif requires a != nil && a.next != nil && b != nil
// @Verif ensures b.next == old(b.next)
caller_wrong :: proc(a, b: ^Node) { remove_next(a) }

// @Verif requires a != nil && b != nil && len(b.children) > 0
// @Verif modifies a.children[:]
forget_other_wrong :: proc(a, b: ^Node) { b.children[0] = nil }
