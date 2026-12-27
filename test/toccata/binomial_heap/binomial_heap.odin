package binomial_heap

// A heap is a list of trees with increasing ranks, and a tree of rank k has children of ranks k - 1, ..., 1, 0. Nothing is ever changed, so
// an old heap can still be used after an operation.
Tree :: struct {
	value, rank: int,
	children, next: ^Tree,
}

/* @Verif
size :: pred(h: ^Tree) -> Nat { 0 if h == nil else 1 + size(h.children) + size(h.next) }
length :: pred(h: ^Tree) -> Nat { 0 if h == nil else 1 + length(h.next) }
count :: pred(h: ^Tree, x: int) -> Nat { 0 if h == nil else (1 if h.value == x else 0) + count(h.children, x) + count(h.next, x) }
power :: pred(n: Nat) -> Nat { 1 if n == 0 else 2 * power(n - 1) }

is_below :: pred(x: int, h: ^Tree) -> bool { h == nil || x <= h.value && is_below(x, h.next) }
// No child is less than its parent.
is_heap :: pred(h: ^Tree) -> bool { h == nil || is_below(h.value, h.children) && is_heap(h.children) && is_heap(h.next) }
// Trees of the ranks k - 1, ..., 1, 0
has_ranks :: pred(h: ^Tree, k: Zahl) -> bool {
	h == nil if k <= 0 else h != nil && h.rank == k - 1 && has_ranks(h.children, k - 1) && has_ranks(h.next, k - 1)
}
// Trees of increasing ranks, from k on
is_binomial :: pred(h: ^Tree, k: Zahl) -> bool { h == nil || 0 <= k && k <= h.rank && has_ranks(h.children, h.rank) && is_binomial(h.next, Zahl(h.rank) + 1) }
is_right :: pred(h: ^Tree, k: Zahl) -> bool { is_heap(h) && is_binomial(h, k) }

is_below_less :: lemma(h: ^Tree, x, y: int) { requires is_below(x, h) && y <= x ensures is_below(y, h) }
below_all :: lemma(h: ^Tree, x, y: int) { requires is_heap(h) && is_below(x, h) && count(h, y) > 0 ensures x <= y }
size_of_tree :: lemma(h: ^Tree, k: Zahl) { requires has_ranks(h, k) && k >= 0 ensures size(h) == power(k) - 1 }
rank_is_length :: lemma(h: ^Tree, k: Zahl) { requires has_ranks(h, k) ensures k <= length(h) }
power_grows :: lemma(m, n: Nat) { requires m <= n ensures power(m) <= power(n) }
size_of_heap :: lemma(h: ^Tree, k: Zahl) {
	requires is_binomial(h, k) && k >= 0
	ensures size(h) >= power(k) * (power(length(h)) - 1)
	assert h != nil ==> size(h.children) == power(h.rank) - 1 && power(k) <= power(h.rank)
	assert h != nil ==> size(h) >= power(h.rank) * (power(length(h)) - 1)
}
*/

// @Verif requires h != nil && is_right(h, 0)
// @Verif ensures count(h, result) > 0 && forall x: int :: count(h, x) > 0 ==> result <= x
get_min :: proc(h: ^Tree) -> int { return h.value if h.next == nil else min(h.value, get_min(h.next)) }

// Two trees of the same rank make one of the next rank. It gets 'next'.
// @Verif requires a != nil && b != nil && a.rank == b.rank && a.rank < max(int)
// @Verif ensures result != nil && result.rank == a.rank + 1 && result.next == next
// @Verif ensures has_ranks(a.children, a.rank) && has_ranks(b.children, b.rank) && a.rank >= 0 ==> has_ranks(result.children, result.rank)
// @Verif ensures is_heap(a) && is_heap(b) && is_heap(next) ==> is_heap(result)
// @Verif ensures forall x: int :: count(result, x) - count(next, x) == count(a, x) - count(a.next, x) + count(b, x) - count(b.next, x)
link :: proc(a, b, next: ^Tree) -> ^Tree {
	if a.value <= b.value do return new_clone(Tree{a.value, a.rank + 1, new_clone(Tree{b.value, b.rank, b.children, a.children}), next})
	return new_clone(Tree{b.value, b.rank + 1, new_clone(Tree{a.value, a.rank, a.children, b.children}), next})
}

// Like adding one to a number in binary
// @Verif requires t != nil && is_heap(t) && t.rank >= 0 && has_ranks(t.children, t.rank) && is_right(h, t.rank)
// @Verif ensures is_right(result, t.rank)
// @Verif ensures forall x: int :: count(result, x) == count(h, x) + count(t, x) - count(t.next, x)
add_tree :: proc(t, h: ^Tree) -> ^Tree {
	if h == nil || t.rank < h.rank do return new_clone(Tree{t.value, t.rank, t.children, h})
	// @Verif use rank_is_length(t.children, t.rank)
	return add_tree(link(t, h, nil), h.next)
}

// @Verif requires is_right(h, 0)
// @Verif ensures is_right(result, 0) && forall y: int :: count(result, y) == count(h, y) + (1 if x == y else 0)
add :: proc(x: int, h: ^Tree) -> ^Tree { return add_tree(new_clone(Tree{value = x}), h) }

// @Verif requires is_right(a, 0) && is_right(b, 0)
// @Verif ensures is_heap(result) && forall k: int :: is_binomial(a, k) && is_binomial(b, k) ==> is_binomial(result, k)
// @Verif ensures forall x: int :: count(result, x) == count(a, x) + count(b, x)
merge :: proc(a, b: ^Tree) -> ^Tree {
	if a == nil do return b
	if b == nil do return a
	if a.rank < b.rank do return new_clone(Tree{a.value, a.rank, a.children, merge(a.next, b)})
	if b.rank < a.rank do return new_clone(Tree{b.value, b.rank, b.children, merge(a, b.next)})
	// @Verif use rank_is_length(a.children, a.rank)
	return add_tree(link(a, b, nil), merge(a.next, b.next))
}

/* @Verif
is_one :: pred(x, y: int) -> Nat { 1 if x == y else 0 }
rank_of_all :: pred(h: ^Tree) -> Zahl { 0 if h == nil else Zahl(h.rank) + 1 }
*/

// The tree with the smallest value, and the others
// @Verif requires h != nil && is_right(h, 0)
// @Verif ensures t != nil && is_below(t.value, h) && is_heap(t) && has_ranks(t.children, t.rank)
// @Verif ensures is_heap(rest) && forall k: Zahl :: is_binomial(h, k) ==> is_binomial(rest, k)
// @Verif ensures forall x: int :: count(h, x) == count(rest, x) + count(t.children, x) + is_one(t.value, x)
take_least :: proc(h: ^Tree) -> (t, rest: ^Tree) {
	if h.next == nil do return h, nil
	t, rest = take_least(h.next)
	if h.value <= t.value do return h, h.next
	return t, new_clone(Tree{h.value, h.rank, h.children, rest})
}

// The children of a tree have decreasing ranks, so the other way round they are a heap.
// @Verif requires has_ranks(h, rank_of_all(h)) && is_heap(h) && is_right(onto, rank_of_all(h))
// @Verif ensures is_right(result, 0) && forall x: int :: count(result, x) == count(h, x) + count(onto, x)
turned :: proc(h, onto: ^Tree) -> ^Tree {
	if h == nil do return onto
	return turned(h.next, new_clone(Tree{h.value, h.rank, h.children, onto}))
}

// @Verif requires h != nil && is_right(h, 0)
// @Verif ensures is_right(rest, 0) && forall x: int :: count(h, x) == count(rest, x) + is_one(least, x)
// @Verif ensures forall x: int :: count(h, x) > 0 ==> least <= x
remove_min :: proc(h: ^Tree) -> (least: int, rest: ^Tree) {
	t, others := take_least(h)
	return t.value, merge(turned(t.children, nil), others)
}
