package tree_of_list

List :: struct($T: typeid) {
	value: T,
	next: ^List(T),
}

Tree :: struct($T: typeid) {
	left: ^Tree(T),
	value: T,
	right: ^Tree(T),
}

/* @Verif
length :: func(l: ^List($T)) -> Nat { 0 if l == nil else 1 + length(l.next) }
size :: func(t: ^Tree($T)) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
height :: func(t: ^Tree($T)) -> Nat { 0 if t == nil else 1 + max(height(t.left), height(t.right)) }
power :: func(n: Zahl) -> Nat { 1 if n <= 0 else 2 * power(n - 1) }

// The tree has the first elements of the list from left to right, and 'rest' is what comes after them.
rest :: func(t: ^Tree($T), l: ^List(T)) -> ^List(T) { l if t == nil else rest(t.right, rest(t.left, l).next) }
is_same :: pred(t: ^Tree($T), l: ^List(T)) -> bool {
	t == nil || is_same(t.left, l) && rest(t.left, l) != nil && rest(t.left, l).value == t.value && is_same(t.right, rest(t.left, l).next)
}
is_low :: pred(t: ^Tree($T)) -> bool { t == nil || power(height(t) - 1) <= size(t) && size(t) < power(height(t)) }
*/

// @Verif requires 0 <= n && n <= length(l)
// @Verif ensures is_same(tree, l) && after == rest(tree, l) && size(tree) == n && length(after) == length(l) - n && is_low(tree)
first :: proc(n: int, l: ^List($T)) -> (tree: ^Tree(T), after: ^List(T)) {
	if n == 0 do return nil, l
	left, middle := first((n - 1) / 2, l)
	right, last := first(n - 1 - (n - 1) / 2, middle.next)
	return new_clone(Tree(T){left, middle.value, right}), last
}

// @Verif requires n == length(l)
// @Verif ensures is_same(result, l) && rest(result, l) == nil && is_low(result)
tree_of_list :: proc(l: ^List($T), n: int) -> ^Tree(T) {
	tree, _ := first(n, l)
	return tree
}
