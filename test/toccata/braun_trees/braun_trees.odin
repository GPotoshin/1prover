package braun_trees

// A heap where a left subtree has as many nodes as the right one, or one more. So it's always as low as it can be, and nothing has to be
// stored for that. Nothing is ever changed, so an old heap can still be used after an operation.
Tree :: struct {
	left: ^Tree,
	value: int,
	right: ^Tree,
}

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
height :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + max(height(t.left), height(t.right)) }
power :: func(n: Zahl) -> Nat { 1 if n <= 0 else 2 * power(n - 1) }
is_one :: func(x, y: int) -> Nat { 1 if x == y else 0 }
count :: func(t: ^Tree, x: int) -> Nat { 0 if t == nil else count(t.left, x) + is_one(t.value, x) + count(t.right, x) }

is_below :: pred(x: int, t: ^Tree) -> bool { t == nil || x <= t.value }
is_heap :: pred(t: ^Tree) -> bool { t == nil || is_below(t.value, t.left) && is_below(t.value, t.right) && is_heap(t.left) && is_heap(t.right) }
is_braun :: pred(t: ^Tree) -> bool { t == nil || (size(t.left) == size(t.right) || size(t.left) == size(t.right) + 1) && is_braun(t.left) && is_braun(t.right) }
is_right :: pred(t: ^Tree) -> bool { is_heap(t) && is_braun(t) }

root_is_least :: lemma(t: ^Tree, x: int) { requires is_heap(t) && count(t, x) > 0 ensures t.value <= x }
larger_is_higher :: lemma(a, b: ^Tree) { requires is_braun(a) && is_braun(b) && size(a) >= size(b) ensures height(a) >= height(b) }
is_low :: lemma(t: ^Tree) { requires is_braun(t) && t != nil ensures power(height(t) - 1) <= size(t) && size(t) < power(height(t)) }
*/

// @Verif requires is_right(t)
// @Verif ensures is_right(result) && size(result) == size(t) + 1 && forall y: int :: count(result, y) == count(t, y) + is_one(x, y)
add :: proc(x: int, t: ^Tree) -> ^Tree {
	if t == nil do return new_clone(Tree{value = x})
	return new_clone(Tree{add(max(x, t.value), t.right), min(x, t.value), t.left})
}

// Any element, the one on the very left
// @Verif requires t != nil && is_right(t)
// @Verif ensures is_right(rest) && size(rest) == size(t) - 1 && forall y: int :: count(t, y) == count(rest, y) + is_one(x, y)
extract :: proc(t: ^Tree) -> (x: int, rest: ^Tree) {
	if t.left == nil do return t.value, nil
	left: ^Tree
	x, left = extract(t.left)
	return x, new_clone(Tree{t.right, t.value, left})
}

// @Verif requires t != nil && is_right(t)
// @Verif ensures is_right(result) && size(result) == size(t) && forall y: int :: count(result, y) + is_one(t.value, y) == count(t, y) + is_one(x, y)
replace_min :: proc(x: int, t: ^Tree) -> ^Tree {
	l, r := t.left, t.right
	if (l == nil || x <= l.value) && (r == nil || x <= r.value) do return new_clone(Tree{l, x, r})
	if r == nil || l.value <= r.value do return new_clone(Tree{replace_min(x, l), l.value, r})
	return new_clone(Tree{l, r.value, replace_min(x, r)})
}

// @Verif requires is_right(l) && is_right(r) && size(r) <= size(l) && size(l) <= size(r) + 1
// @Verif ensures is_right(result) && size(result) == size(l) + size(r) && forall y: int :: count(result, y) == count(l, y) + count(r, y)
merge :: proc(l, r: ^Tree) -> ^Tree {
	if r == nil do return l
	if l.value <= r.value do return new_clone(Tree{r, l.value, merge(l.left, l.right)})
	x, rest := extract(l)
	return new_clone(Tree{replace_min(x, r), r.value, rest})
}

// @Verif requires t != nil && is_right(t)
// @Verif ensures is_right(rest) && size(rest) == size(t) - 1 && forall y: int :: count(t, y) == count(rest, y) + is_one(least, y)
// @Verif ensures forall y: int :: count(t, y) > 0 ==> least <= y
remove_min :: proc(t: ^Tree) -> (least: int, rest: ^Tree) { return t.value, merge(t.left, t.right) }

// The size in O(log² n), from 'Three Algorithms on Braun Trees' by Chris Okasaki. There is at most one node more than m.
// @Verif requires is_braun(t) && 0 <= m && m <= size(t) && size(t) <= Zahl(m) + 1
// @Verif ensures result == size(t) - m
one_more :: proc(t: ^Tree, m: int) -> int {
	if t == nil do return 0
	if m == 0 do return 1
	return one_more(t.left, m / 2) if m % 2 == 1 else one_more(t.right, m / 2 - 1)
}

// @Verif requires is_braun(t) && size(t) <= max(int)
// @Verif ensures result == size(t)
fast_size :: proc(t: ^Tree) -> int {
	if t == nil do return 0
	m := fast_size(t.right)
	return 1 + 2 * m + one_more(t.left, m)
}
