package fill

// Traversing a tree inorder, filling an array with the elements (Why3 gallery, examples/fill.mlw, from Rustan Leino's
// Dafny tutorial at VSTTE 2012). Why3's `tree = Null | Node tree elt tree` is a pointer with nil for Null.
//
// The original's last clause is `forall i. start <= i < result -> contains t a[i]`: everything written is an element of the
// tree. The first clause keeps the prefix that was there before untouched, which is what lets the recursion be about a
// slice of the very same array.

Tree :: struct($T: typeid) {
	left:  ^Tree(T),
	value: T,
	right: ^Tree(T),
}

/* @Verif
contains :: pred(t: ^Tree($T), x: $T) -> bool { t != nil && (contains(t.left, x) || x == t.value || contains(t.right, x)) }
size :: pred(t: ^Tree($T)) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
*/

// @Verif requires 0 <= start && start <= len(a)
// @Verif ensures start <= result && result <= len(a)
// @Verif ensures forall i in 0..<start :: a[i] == old(a)[i]
// @Verif ensures forall i in start..<result :: contains(t, a[i])
// @Verif decreases size(t)
fill :: proc(t: ^Tree(int), a: []int, start: int) -> int {
	if t == nil {
		return start
	}
	res := fill(t.left, a, start)
	if res != len(a) {
		a[res] = t.value
		return fill(t.right, a, res + 1)
	}
	return res
}
