package tree_of_array

// Tree of array (Why3 gallery, examples/tree_of_array.mlw): the array's elements cut in the middle and put into a balanced
// binary tree, so that the inorder traversal of the result is the array as it is.
//
// The original's clause is about `to_list a lo hi`, the array slice as a list, and `inorder result`. odin-prover does not build
// a list out of a tree, so `inorder_is` says the same thing by threading an index: the tree's inorder is exactly
// a[lo .. lo+size). That is the device `rest`/`is_same` in tree_of_list uses.

Tree :: struct($T: typeid) {
	left:  ^Tree(T),
	value: T,
	right: ^Tree(T),
}

/* @Verif
size :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
height :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else 1 + max(height(t.left), height(t.right)) }
power :: pred(n: Zahl) -> Nat { 1 if n <= 0 else 2 * power(n - 1) }

// the inorder traversal of t is exactly a[lo .. lo + size(t)), the `to_list a lo hi` of the original
inorder_is :: pred(t: ^Tree($T), a: []$T, lo: int) -> bool {
	t == nil || (inorder_is(t.left, a, lo) &&
	             lo + size(t.left) < len(a) && a[lo + size(t.left)] == t.value &&
	             inorder_is(t.right, a, lo + size(t.left) + 1))
}
*/

// @Verif requires 0 <= lo && lo <= hi && hi <= len(a)
// @Verif ensures size(result) == hi - lo
// @Verif ensures inorder_is(result, a, lo)
// @Verif ensures size(result) > 0 ==> (power(height(result) - 1) <= size(result) && size(result) < power(height(result)))
// @Verif decreases hi - lo
tree_of_array_aux :: proc(a: []int, lo, hi: int) -> ^Tree(int) {
	if hi == lo {
		return nil
	}
	mid := lo + (hi - lo) / 2
	left := tree_of_array_aux(a, lo, mid)
	right := tree_of_array_aux(a, mid + 1, hi)
	return new_clone(Tree(int){left, a[mid], right})
}

// @Verif ensures inorder_is(result, a, 0)
// @Verif ensures size(result) > 0 ==> (power(height(result) - 1) <= size(result) && size(result) < power(height(result)))
tree_of_array :: proc(a: []int) -> ^Tree(int) {
	return tree_of_array_aux(a, 0, len(a))
}
