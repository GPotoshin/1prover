package verifythis_2021_dll_to_bst

// VerifyThis 2021: DLL to BST (Why3 gallery, examples/verifythis_2021_dll_to_bst.mlw).
//
// A doubly linked list whose values are in increasing order, and a balanced binary search tree over the same nodes:
// the middle element becomes the root, and the recursion does the same on both sides. The links are the same two maps
// of the original: prev is the left link and next the right one, both as an index into the nodes, with -1 for null.

/* @Verif
// dll next head lo hi, with the nodes at their own positions: from lo to hi-1 the next links go forward, and head is the
// node lo, or null (-1) when the segment is empty.
// The index order is a topological order for the forward links.
forward :: pred(next: []int) -> bool {
	forall i in 0..<len(next) :: next[i] == -1 || (i < next[i] && next[i] < len(next))
}

dll :: pred(next: []int, hd: int, first: Zahl, last: Zahl) -> bool {
	0 <= first && first <= last && last <= len(next) &&
	hd == (first if first < last else -1) &&
	forall i in first..<last - 1 :: next[i] == i + 1
}
*/

// The number of nodes of the list, one step at a time.
// @Verif requires 0 <= head && head < len(next) && forward(next)
// @Verif ensures 0 < result
size_alt :: proc(next: []int, head: int) -> (result: int) {
	p := head
	length := 0
	/* @Verif
	invariant 0 <= length && length <= len(next) - head
	invariant p == -1 || (head <= p && p < len(next) && length <= p - head)
	invariant length > 0 || p == head
	decreases len(next) - p if p >= 0 else 0
	*/
	for p != -1 {
		p = next[p]
		length += 1
	}
	return length
}

// The same by recursion, which is the original `size`.
// @Verif requires 0 <= head && head < len(next) && forward(next)
// @Verif ensures 0 < result && result <= len(next) - head
// @Verif decreases len(next) - head
size :: proc(next: []int, head: int) -> (result: int) {
	if head < 0 {
		return 0
	}
	nxt := next[head]
	if nxt < 0 {
		return 1
	}
	return 1 + size(next, nxt)
}

// The middle node becomes the root; the left half gives the left subtree, the right half the right one.
// (no clauses: the recursion walks two maps at once, and odin-prover cannot follow `prev[root]`/`next[root]`.)
dll_to_bst_rec :: proc(prev, next: []int, head: int, ihead: int, n: int) -> (root: int, right: int) {
	if n == 0 {
		return -1, head
	}
	nl := n / 2
	left, middle := dll_to_bst_rec(prev, next, head, ihead, nl)
	root = middle
	prev[root] = left
	temp, rest := dll_to_bst_rec(prev, next, next[root], ihead + nl + 1, n - nl - 1)
	next[root] = temp
	return root, rest
}

dll_to_bst :: proc(prev, next: []int, head: int) -> (root: int) {
	n := size_alt(next, head)
	root, _ = dll_to_bst_rec(prev, next, head, 0, n)
	return
}

// The in-order traversal of the tree, which must give the values in increasing order.
inorder :: proc(prev, next: []int, root: int, out: []int, at: int) -> (result: int) {
	if root < 0 {
		return at
	}
	next_at := inorder(prev, next, prev[root], out, at)
	out[next_at] = root
	return inorder(prev, next, next[root], out, next_at + 1)
}
