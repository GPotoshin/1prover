package tree_height

// The height of a tree without a recursion that goes as deep as the tree
Tree :: struct($T: typeid) {
	left: ^Tree(T),
	value: T,
	right: ^Tree(T),
}

/* @Verif
height :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else 1 + max(height(t.left), height(t.right)) }
size :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
*/

// What is still to do above the tree that is measured now: the right side of a node, or, if that one is measured now, the left one is so high.
Rest :: struct($T: typeid) {
	right: ^Tree(T),
	left_height: int,
	is_right: bool,
	next: ^Rest(T),
}

/* @Verif
finished :: pred(rest: ^Rest($T), h: Zahl) -> Zahl {
	h if rest == nil else finished(rest.next, 1 + max(rest.left_height if rest.is_right else height(rest.right), h))
}
steps :: pred(rest: ^Rest($T)) -> Nat { 0 if rest == nil else steps(rest.next) + (1 if rest.is_right else 3 + 4 * size(rest.right)) }

is_not_lower :: lemma(rest: ^Rest($T), h: Zahl) { ensures h <= finished(rest, h) }
*/

// @Verif requires height(t) <= max(int)
// @Verif ensures result == height(t)
height_by_loop :: proc(t: ^Tree($T)) -> (result: int) {
	rest: ^Rest(T)
	now, is_measured := t, false
	// @Verif invariant finished(rest, result if is_measured else height(now)) == height(t)
	// @Verif decreases steps(rest) + (0 if is_measured else 1 + 4 * size(now))
	for !is_measured || rest != nil {
		switch {
		case !is_measured && now == nil:
			result, is_measured = 0, true
		case !is_measured:
			rest = new_clone(Rest(T){right = now.right, next = rest})
			now = now.left
		case rest.is_right:
			result = 1 + max(rest.left_height, result)
			rest = rest.next
		case:
			now, is_measured = rest.right, false
			rest = new_clone(Rest(T){left_height = result, is_right = true, next = rest.next})
		}
	}
	return
}

// Trees with the number of nodes above them
Stack :: struct($T: typeid) {
	depth: int,
	tree: ^Tree(T),
	next: ^Stack(T),
}

/* @Verif
highest :: pred(s: ^Stack($T)) -> Zahl { 0 if s == nil else max(s.depth + height(s.tree), highest(s.next)) }
sizes :: pred(s: ^Stack($T)) -> Nat { 0 if s == nil else size(s.tree) + sizes(s.next) }
*/

// @Verif requires best >= 0 && highest(s) <= max(int)
// @Verif ensures result == max(best, highest(s))
// @Verif decreases sizes(s), s
height_of_stack :: proc(best: int, s: ^Stack($T)) -> int {
	if s == nil do return best
	if s.tree == nil do return height_of_stack(max(best, s.depth), s.next)
	right := new_clone(Stack(T){s.depth + 1, s.tree.right, s.next})
	return height_of_stack(best, new_clone(Stack(T){s.depth + 1, s.tree.left, right}))
}

// @Verif requires height(t) <= max(int)
// @Verif ensures result == height(t)
height_by_stack :: proc(t: ^Tree($T)) -> int { return height_of_stack(0, new_clone(Stack(T){0, t, nil})) }
