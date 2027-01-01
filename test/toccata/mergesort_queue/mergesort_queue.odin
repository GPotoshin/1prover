package mergesort_queue

/*
Mergesort over a queue, Why3 gallery entry `mergesort_queue`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_queue.en.html), module MergesortQueue.

Why3 uses `queue.Queue`, whose implementation is not part of the entry: it only has the signature
(create, push, safe_pop, safe_peek, is_empty, length, occ_all). Odin has no queue in core, so the queue
is written here as the list of its elements: a procedure takes the queue it works on and gives back the
queue it made, and nothing is ever changed, so an old queue stays what it was. That is also why `push`
returns a new queue with the element at the end instead of writing it behind the last node: a queue is
a value here, the way it is in Why3.

`safe_pop` and `safe_peek` are named after the Why3 ones: they require a non-empty queue.

Why3's `elt` with an abstract `le` is `int` with `<=`; `sorted` is `sorted_list`; `permut_all` is "the
same count of every value", which is `qocc`; `mem` is `qmem`.

`occ_all x q` is a multiset count, so `qocc` is `occ` over the elements.
*/

List :: struct {
	value: int,
	next:  ^List,
}

/* @Verif
length :: func(q: ^List) -> Nat { 0 if q == nil else 1 + length(q.next) }

// the queue with `b` behind it
joined :: func(a, b: ^List) -> ^List { b if a == nil else &List{a.value, joined(a.next, b)} }

// no value of the queue is less than x
is_below :: pred(x: Zahl, q: ^List) -> bool { q == nil || (x <= q.value && is_below(x, q.next)) }

// every value is no greater than the one after it, which is that the rest is below the first
sorted_list :: pred(q: ^List) -> bool { q == nil || (is_below(q.value, q.next) && sorted_list(q.next)) }

occ :: func(x: Zahl, q: ^List) -> Nat {
	0 if q == nil else (1 if q.value == x else 0) + occ(x, q.next)
}

mem :: pred(x: Zahl, q: ^List) -> bool { 0 < occ(x, q) }

// the queue keeps the names of the Why3 interface; it is its own list of elements
qlen :: func(q: ^List) -> Nat { length(q) }
qsorted :: pred(q: ^List) -> bool { sorted_list(q) }
qocc :: func(x: Zahl, q: ^List) -> Nat { occ(x, q) }
qmem :: pred(x: Zahl, q: ^List) -> bool { mem(x, q) }

length_joined :: lemma(a, b: ^List) { ensures length(joined(a, b)) == length(a) + length(b) }
occ_joined :: lemma(x: Zahl, a, b: ^List) { ensures occ(x, joined(a, b)) == occ(x, a) + occ(x, b) }

// a value no greater than one that everything of a queue is above is above them as well
is_below_less :: lemma(q: ^List, x, y: Zahl) { requires is_below(x, q) && y <= x ensures is_below(y, q) }
// being above everything of `a` and of `b` is being above everything of `a` followed by `b`
is_below_joined :: lemma(x: Zahl, a, b: ^List) {
	requires is_below(x, joined(a, b))
	ensures is_below(x, a) && is_below(x, b)
}
*/

// Why3's `create ()`
/* @Verif
ensures qlen(result) == 0
ensures forall x: Zahl :: qocc(x, result) == 0
*/
create :: proc() -> (q: ^List) {
	return
}

/* @Verif
ensures result == (qlen(q) == 0)
*/
is_empty_q :: proc(q: ^List) -> (result: bool) {
	return q == nil
}

// `push (safe_pop q2) q`: add at the end, so the elements stay in the order they were pushed
/* @Verif
decreases qlen(q)
ensures result == joined(q, &List{x, nil})
ensures qlen(result) == qlen(q) + 1
ensures qocc(x, result) == qocc(x, q) + 1
ensures forall y: Zahl :: y != x ==> qocc(y, result) == qocc(y, q)
ensures qsorted(result) == false || qsorted(q)
*/
push :: proc(x: int, q: ^List) -> (result: ^List) {
	if q == nil do return new_clone(List{x, nil})
	return new_clone(List{q.value, push(x, q.next)})
}

/* @Verif
requires qlen(q) > 0
ensures result == q.value
ensures qlen(rest) == qlen(q) - 1
ensures qocc(result, rest) == qocc(result, q) - 1
ensures forall y: Zahl :: y != result ==> qocc(y, rest) == qocc(y, q)
ensures forall x: Zahl :: qocc(x, rest) <= qocc(x, q)
ensures qmem(result, q)
*/
safe_pop :: proc(q: ^List) -> (result: int, rest: ^List) {
	return q.value, q.next
}

/* @Verif
requires qlen(q) > 0
ensures result == q.value
ensures qmem(result, q)
*/
safe_peek :: proc(q: ^List) -> (result: int) {
	return q.value
}

// merge two sorted queues: take the smaller of the two fronts, then merge what is left
/* @Verif
requires qsorted(q1) && qsorted(q2)
decreases qlen(q1) + qlen(q2)
ensures qsorted(result)
ensures qlen(result) == qlen(q1) + qlen(q2)
ensures forall x: Zahl :: qocc(x, result) == qocc(x, q1) + qocc(x, q2)
ensures forall x: Zahl :: qmem(x, result) == (qmem(x, q1) || qmem(x, q2))
ensures forall x: Zahl :: is_below(x, q1) && is_below(x, q2) ==> is_below(x, result)
*/
merge :: proc(q1, q2: ^List) -> (result: ^List) {
	if q1 == nil do return q2
	if q2 == nil do return q1
	if q1.value <= q2.value {
		return new_clone(List{q1.value, merge(q1.next, q2)})
	}
	return new_clone(List{q2.value, merge(q1, q2.next)})
}

// The sort: deal the queue into two halves, sort each, and merge them back.
/* @Verif
decreases qlen(q)
ensures qsorted(result)
ensures forall x: Zahl :: qocc(x, result) == qocc(x, q)
*/
mergesort :: proc(q: ^List) -> (result: ^List) {
	if q == nil || q.next == nil do return q
	q1, q2: ^List
	r := q
	/* @Verif
	invariant forall x: Zahl :: qocc(x, q1) + qocc(x, q2) + qocc(x, r) == qocc(x, q)
	invariant qlen(q1) + qlen(q2) + qlen(r) == qlen(q)
	invariant qlen(q1) == qlen(q2) || (r == nil && qlen(q1) == qlen(q2) + 1)
	decreases qlen(r)
	*/
	for r != nil {
		x, rest := safe_pop(r)
		q1 = push(x, q1)
		r = rest
		if r != nil {
			y, other := safe_pop(r)
			q2 = push(y, q2)
			r = other
		}
	}
	return merge(mergesort(q1), mergesort(q2))
}
