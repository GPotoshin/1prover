package skew_heaps

// Skew heaps (Why3 gallery, examples/skew_heaps.mlw). A heap is a binary tree whose left and right subtrees are swapped on
// the way up, so nothing has to be stored for balancing: the worst case is a linear tree, the amortised one logarithmic. The
// original proves `merge` against `bintree.Occ`; that is `count` here. At the end heapsort fills the array with the minimum
// over and over.

Tree :: struct {
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }
count :: func(t: ^Tree, x: int) -> Nat { 0 if t == nil else count(t.left, x) + is_one(t.value, x) + count(t.right, x) }
is_one :: func(x, y: int) -> Nat { 1 if x == y else 0 }

is_below :: pred(x: int, t: ^Tree) -> bool { t == nil || x <= t.value }
is_heap :: pred(t: ^Tree) -> bool { t == nil || (is_below(t.value, t.left) && is_below(t.value, t.right) && is_heap(t.left) && is_heap(t.right)) }

root_is_least :: lemma(t: ^Tree, x: int) { requires is_heap(t) && count(t, x) > 0 ensures t.value <= x }
*/

/* @Verif
ensures is_heap(result) && size(result) == 1 && count(result, x) == 1
*/
singleton :: proc(x: int) -> ^Tree {
	return new_clone(Tree{nil, x, nil})
}

/* @Verif
requires is_heap(t1) && is_heap(t2)
decreases size(t1) + size(t2)
ensures is_heap(result)
ensures size(result) == size(t1) + size(t2)
ensures forall y: int :: count(result, y) == count(t1, y) + count(t2, y)
*/
merge :: proc(t1, t2: ^Tree) -> ^Tree {
	if t1 == nil do return t2
	if t2 == nil do return t1
	if t1.value <= t2.value do return new_clone(Tree{merge(t1.right, t2), t1.value, t1.left})
	return new_clone(Tree{merge(t2.right, t1), t2.value, t2.left})
}

/* @Verif
requires is_heap(t)
ensures is_heap(result) && size(result) == size(t) + 1
ensures forall y: int :: count(result, y) == count(t, y) + is_one(x, y)
*/
add :: proc(x: int, t: ^Tree) -> ^Tree {
	return merge(new_clone(Tree{nil, x, nil}), t)
}

/* @Verif
requires is_heap(t) && t != nil
ensures is_heap(result) && size(result) == size(t) - 1
ensures forall y: int :: count(t, y) == count(result, y) + is_one(t.value, y)
*/
remove_min :: proc(t: ^Tree) -> ^Tree {
	return merge(t.left, t.right)
}

/* @Verif
requires is_heap(t) && t != nil
ensures is_heap(t) && result == t.value
*/
get_min :: proc(t: ^Tree) -> int {
	return t.value
}

// Heapsort: fill the heap from the array, then take the minimum out of it n times. The original proves `sorted` and
// `permut_all`; here the array is `is_sorted` and its multiset is kept by `count_equal`.
/* @Verif
ensures is_sorted(a)
ensures forall y: int :: count_equal(a, y, 0, len(a)) == count_equal(old(a), y, 0, len(a))
*/
heapsort :: proc(a: []int) {
	n := len(a)
	t: ^Tree
	/* @Verif
	invariant is_heap(t) && size(t) == i
	invariant forall y: int :: count(t, y) == count_equal(a, y, 0, i)
	*/
	for i := 0; i < n; i += 1 {
		t = add(a[i], t)
	}
	/* @Verif
	invariant is_heap(t) && size(t) == n - i
	invariant is_sorted(a, 0, i)
	invariant forall j in 0..<i, k: int :: count(t, k) > 0 ==> a[j] <= k
	invariant forall y: int :: count(t, y) + count_equal(a, y, 0, i) == count_equal(old(a), y, 0, n)
	*/
	for i := 0; i < n; i += 1 {
		a[i] = get_min(t)
		t = remove_min(t)
	}
}
