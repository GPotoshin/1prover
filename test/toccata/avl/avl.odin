package avl

/*
Balanced trees, translated from the Why3 proof "AVL trees" by Martin Clochard:
https://toccata.gitlabpages.inria.fr/toccata/gallery/avl.en.html

A tree is a sequence of values that is quick to change at any place. How a place is found isn't a part of it: in Why3 there is a
selector for that, and here there are the two that everybody needs, by position and by order.

Nothing in a tree is ever changed, so an old one stays what it was, and trees can share their parts.
*/

BALANCE :: 1 // how much higher one side can be than the other one
MOST :: 1 << 60 // values in a tree

Node :: struct($T: typeid) {
	left: ^Node(T),
	value: T,
	right: ^Node(T),
	height: int,
	count: int,
}

/* @Verif
List :: struct($T: typeid) { first: T, rest: ^List(T) }

// The values of the tree from left to right, and then the rest
listed :: func(t: ^Node($T), rest: ^List(T)) -> ^List(T) {
	rest if t == nil else listed(t.left, &List(T){t.value, listed(t.right, rest)})
}
height_of :: func(t: ^Node($T)) -> Nat { 0 if t == nil else 1 + max(height_of(t.left), height_of(t.right)) }
count_of :: func(t: ^Node($T)) -> Nat { 0 if t == nil else 1 + count_of(t.left) + count_of(t.right) }

// From a to b something is only added, and it is at most one level higher
grows :: pred(a, b: Nat) { a <= b && b <= a + 1 }
are_close :: pred(l, r: ^Node($T), distance: int) { height_of(l) - height_of(r) <= distance && height_of(r) - height_of(l) <= distance }
is_balanced :: pred(t: ^Node($T)) -> bool {
	t == nil || t.height == height_of(t) && t.count == count_of(t) && are_close(t.left, t.right, BALANCE) && is_balanced(t.left) && is_balanced(t.right)
}
fit :: pred(l, r: ^Node($T)) { is_balanced(l) && is_balanced(r) && count_of(l) + count_of(r) < MOST }

contains :: pred(t: ^Node($T), x: T) -> bool { t != nil && (t.value == x || contains(t.left, x) || contains(t.right, x)) }

height_is_less :: lemma(t: ^Node($T)) { ensures height_of(t) <= count_of(t) }
*/

// @Verif requires is_balanced(t)
// @Verif ensures result == height_of(t)
height :: proc(t: ^Node($T)) -> int { return t.height if t != nil else 0 }

// @Verif requires is_balanced(t)
// @Verif ensures result == count_of(t)
count :: proc(t: ^Node($T)) -> int { return t.count if t != nil else 0 }

/* @Verif
requires fit(l, r) && are_close(l, r, BALANCE)
ensures is_balanced(result) && height_of(result) == 1 + max(height_of(l), height_of(r)) && count_of(result) == 1 + count_of(l) + count_of(r)
ensures forall rest: ^List(T) :: listed(result, rest) == listed(l, &List(T){value, listed(r, rest)})
ensures forall x: T :: contains(result, x) == (x == value || contains(l, x) || contains(r, x))
*/
make_node :: proc(l: ^Node($T), value: T, r: ^Node(T)) -> ^Node(T) {
	return new_clone(Node(T){l, value, r, 1 + max(height(l), height(r)), 1 + count(l) + count(r)})
}

/* @Verif
requires fit(l, r) && are_close(l, r, BALANCE + 1)
ensures is_balanced(result) && count_of(result) == 1 + count_of(l) + count_of(r)
ensures grows(height_of(result), 1 + max(height_of(l), height_of(r)))
ensures are_close(l, r, BALANCE) ==> height_of(result) == 1 + max(height_of(l), height_of(r))
ensures forall rest: ^List(T) :: listed(result, rest) == listed(l, &List(T){value, listed(r, rest)})
ensures forall x: T :: contains(result, x) == (x == value || contains(l, x) || contains(r, x))
*/
balance :: proc(l: ^Node($T), value: T, r: ^Node(T)) -> ^Node(T) {
	if height(l) > height(r) + BALANCE {
		if height(l.left) >= height(l.right) do return make_node(l.left, l.value, make_node(l.right, value, r))
		middle := l.right
		return make_node(make_node(l.left, l.value, middle.left), middle.value, make_node(middle.right, value, r))
	}
	if height(r) > height(l) + BALANCE {
		if height(r.right) >= height(r.left) do return make_node(make_node(l, value, r.left), r.value, r.right)
		middle := r.left
		return make_node(make_node(l, value, middle.left), middle.value, make_node(middle.right, r.value, r.right))
	}
	return make_node(l, value, r)
}

// THE ENDS

/* @Verif
requires fit(t, nil)
ensures is_balanced(result) && count_of(result) == count_of(t) + 1 && grows(height_of(t), height_of(result))
ensures forall rest: ^List(T) :: listed(result, rest) == &List(T){value, listed(t, rest)}
ensures forall x: T :: contains(result, x) == (x == value || contains(t, x))
*/
add_first :: proc(value: $T, t: ^Node(T)) -> ^Node(T) {
	if t == nil do return make_node(t, value, t)
	return balance(add_first(value, t.left), t.value, t.right)
}

/* @Verif
requires fit(t, nil)
ensures is_balanced(result) && count_of(result) == count_of(t) + 1 && grows(height_of(t), height_of(result))
ensures forall rest: ^List(T) :: listed(result, rest) == listed(t, &List(T){value, rest})
ensures forall x: T :: contains(result, x) == (x == value || contains(t, x))
*/
add_last :: proc(t: ^Node($T), value: T) -> ^Node(T) {
	if t == nil do return make_node(t, value, t)
	return balance(t.left, t.value, add_last(t.right, value))
}

/* @Verif
requires fit(t, nil) && t != nil
ensures is_balanced(others) && count_of(others) == count_of(t) - 1 && grows(height_of(others), height_of(t))
ensures forall rest: ^List(T) :: listed(t, rest) == &List(T){first, listed(others, rest)}
ensures forall x: T :: contains(t, x) == (x == first || contains(others, x))
*/
take_first :: proc(t: ^Node($T)) -> (first: T, others: ^Node(T)) {
	if t.left == nil do return t.value, t.right
	first, others = take_first(t.left)
	return first, balance(others, t.value, t.right)
}

/* @Verif
requires fit(t, nil) && t != nil
ensures is_balanced(others) && count_of(others) == count_of(t) - 1 && grows(height_of(others), height_of(t))
ensures forall rest: ^List(T) :: listed(t, rest) == listed(others, &List(T){last, rest})
*/
take_last :: proc(t: ^Node($T)) -> (others: ^Node(T), last: T) {
	if t.right == nil do return t.left, t.value
	others, last = take_last(t.right)
	return balance(t.left, t.value, others), last
}

// JOINING AND SPLITTING

/* @Verif
requires fit(l, r) && are_close(l, r, BALANCE)
ensures is_balanced(result) && count_of(result) == count_of(l) + count_of(r) && grows(max(height_of(l), height_of(r)), height_of(result))
ensures forall rest: ^List(T) :: listed(result, rest) == listed(l, listed(r, rest))
ensures forall x: T :: contains(result, x) == (contains(l, x) || contains(r, x))
*/
fuse :: proc(l, r: ^Node($T)) -> ^Node(T) {
	if l == nil do return r
	if r == nil do return l
	first, others := take_first(r)
	return balance(l, first, others)
}

/* @Verif
requires fit(l, r)
ensures is_balanced(result) && count_of(result) == 1 + count_of(l) + count_of(r) && grows(max(height_of(l), height_of(r)), height_of(result))
ensures forall rest: ^List(T) :: listed(result, rest) == listed(l, &List(T){value, listed(r, rest)})
ensures forall x: T :: contains(result, x) == (x == value || contains(l, x) || contains(r, x))
*/
join :: proc(l: ^Node($T), value: T, r: ^Node(T)) -> ^Node(T) {
	if l == nil do return add_first(value, r)
	if r == nil do return add_last(l, value)
	if height(l) > height(r) + BALANCE do return balance(l.left, l.value, join(l.right, value, r))
	if height(r) > height(l) + BALANCE do return balance(join(l, value, r.left), r.value, r.right)
	return make_node(l, value, r)
}

/* @Verif
requires fit(l, r)
ensures is_balanced(result) && count_of(result) == count_of(l) + count_of(r)
ensures forall rest: ^List(T) :: listed(result, rest) == listed(l, listed(r, rest))
*/
concat :: proc(l, r: ^Node($T)) -> ^Node(T) {
	if l == nil do return r
	if r == nil do return l
	first, others := take_first(r)
	return join(l, first, others)
}

// BY POSITION

/* @Verif
is_at :: pred(list: ^List($T), i: int, value: T) -> bool {
	list != nil && (list.first == value if i <= 0 else is_at(list.rest, i - 1, value))
}
is_at_in_rest :: lemma(t: ^Node($T), rest: ^List(T), i: int, value: T) {
	requires i >= count_of(t)
	ensures is_at(listed(t, rest), i, value) == is_at(rest, i - count_of(t), value)
}
*/

/* @Verif
requires fit(t, nil) && 0 <= i && i < count_of(t)
ensures forall rest: ^List(T) :: is_at(listed(t, rest), i, result)
*/
value_at :: proc(t: ^Node($T), i: int) -> T {
	before := count(t.left)
	if i < before do return value_at(t.left, i)
	if i > before do return value_at(t.right, i - before - 1)
	return t.value
}

/* @Verif
requires fit(t, nil) && 0 <= n && n <= count_of(t)
ensures fit(left, right) && count_of(left) == n && count_of(right) == count_of(t) - n
ensures forall rest: ^List(T) :: listed(t, rest) == listed(left, listed(right, rest))
*/
split_at :: proc(t: ^Node($T), n: int) -> (left, right: ^Node(T)) {
	if t == nil do return
	before := count(t.left)
	if n <= before {
		first, others := split_at(t.left, n)
		return first, join(others, t.value, t.right)
	}
	first, others := split_at(t.right, n - before - 1)
	return join(t.left, t.value, first), others
}

// BY ORDER

/* @Verif
is_in :: pred(list: ^List($T), x: T) -> bool { list != nil && (list.first == x || is_in(list.rest, x)) }
is_in_listed :: lemma(t: ^Node($T), rest: ^List(T), x: T) { ensures is_in(listed(t, rest), x) == (contains(t, x) || is_in(rest, x)) }

in_order :: pred(list: ^List($T), less: proc(a, b: T) -> bool) -> bool {
	list == nil || in_order(list.rest, less) && forall x: T :: is_in(list.rest, x) ==> less(list.first, x)
}
is_ordered :: pred(t: ^Node($T), less: proc(a, b: T) -> bool) -> bool {
	t == nil || is_ordered(t.left, less) && is_ordered(t.right, less) &&
		(forall x: T :: contains(t.left, x) ==> less(x, t.value)) && (forall x: T :: contains(t.right, x) ==> less(t.value, x))
}
order_of_listed :: lemma(t: ^Node($T), rest: ^List(T), less: proc(a, b: T) -> bool) {
	requires is_strict_weak_order(less)
	ensures in_order(listed(t, rest), less) == (is_ordered(t, less) && in_order(rest, less) && forall x, y: T :: contains(t, x) && is_in(rest, y) ==> less(x, y))
}
*/

/* @Verif
requires is_strict_weak_order(less) && in_order(listed(t, nil), less)
ensures found ==> contains(t, value) && !less(value, key) && !less(key, value)
ensures !found ==> forall x: T :: contains(t, x) ==> less(x, key) || less(key, x)
*/
find :: proc(t: ^Node($T), key: T, less: proc(a, b: T) -> bool) -> (value: T, found: bool) {
	if t == nil do return
	if less(key, t.value) do return find(t.left, key, less)
	if less(t.value, key) do return find(t.right, key, less)
	return t.value, true
}

/* @Verif
requires is_strict_weak_order(less) && in_order(listed(t, nil), less) && fit(t, nil)
ensures in_order(listed(result, nil), less) && is_balanced(result) && grows(height_of(t), height_of(result)) && grows(count_of(t), count_of(result))
ensures forall x: T :: contains(result, x) == (x == value || contains(t, x) && (less(x, value) || less(value, x)))
*/
insert :: proc(t: ^Node($T), value: T, less: proc(a, b: T) -> bool) -> ^Node(T) {
	if t == nil do return make_node(t, value, t)
	if less(value, t.value) do return balance(insert(t.left, value, less), t.value, t.right)
	if less(t.value, value) do return balance(t.left, t.value, insert(t.right, value, less))
	return make_node(t.left, value, t.right)
}

/* @Verif
requires is_strict_weak_order(less) && in_order(listed(t, nil), less) && fit(t, nil)
ensures in_order(listed(result, nil), less) && is_balanced(result) && grows(height_of(result), height_of(t)) && grows(count_of(result), count_of(t))
ensures forall x: T :: contains(result, x) == (contains(t, x) && (less(x, key) || less(key, x)))
*/
remove :: proc(t: ^Node($T), key: T, less: proc(a, b: T) -> bool) -> ^Node(T) {
	if t == nil do return t
	if less(key, t.value) do return balance(remove(t.left, key, less), t.value, t.right)
	if less(t.value, key) do return balance(t.left, t.value, remove(t.right, key, less))
	return fuse(t.left, t.right)
}

/* @Verif
requires is_strict_weak_order(less) && in_order(listed(t, nil), less) && fit(t, nil)
ensures in_order(listed(before, nil), less) && in_order(listed(after, nil), less)
ensures is_balanced(before) && is_balanced(after) && count_of(before) + count_of(after) <= count_of(t)
ensures forall x: T :: contains(before, x) == (contains(t, x) && less(x, key))
ensures forall x: T :: contains(after, x) == (contains(t, x) && less(key, x))
*/
split :: proc(t: ^Node($T), key: T, less: proc(a, b: T) -> bool) -> (before, after: ^Node(T)) {
	if t == nil do return
	if less(key, t.value) {
		first, others := split(t.left, key, less)
		return first, join(others, t.value, t.right)
	}
	if less(t.value, key) {
		first, others := split(t.right, key, less)
		return join(t.left, t.value, first), others
	}
	return t.left, t.right
}
