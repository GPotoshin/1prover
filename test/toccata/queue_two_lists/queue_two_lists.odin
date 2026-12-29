package queue_two_lists

// A queue in two lists: the front keeps the newest entries, backwards, and the rear keeps the oldest ones, which is where
// they leave. When the rear is empty the front is turned over into it.
//
// Why3 keeps the whole sequence as a ghost field of the record and says what the record means through three invariants of
// the abstract type. Here the sequence is a pair of preds over the record: how many elements it has, and which one is at a
// position. So every clause speaks about `size(q)` and `item(q, i)` instead of about a ghost `seq`.

List :: struct($T: typeid) {
	first: T,
	rest:  ^List(T),
}

Queue :: struct($T: typeid) {
	front: ^List(T), // the entry side, the newest first
	rear:  ^List(T), // the exit side, the oldest first
}

/* @Verif
length :: pred(l: ^List($T)) -> Nat { 0 if l == nil else 1 + length(l.rest) }

size :: pred(q: Queue($T)) -> Nat { length(q.front) + length(q.rear) }
size :: pred(q: ^Queue($T)) -> Nat { length(q.front) + length(q.rear) }

head :: pred(l: ^List($T), i: Zahl) -> T { l.first if l == nil || i <= 0 else head(l.rest, i - 1) }

// The element at a position of the sequence: the rear first, then the front backwards.
item :: pred(q: ^Queue($T), i: Zahl) -> T {
	(head(q.rear, i) if i < length(q.rear) else head(q.front, length(q.front) - 1 - (i - length(q.rear)))) if 0 <= i && i < size(q) else q.rear.first
}
item :: pred(q: Queue($T), i: Zahl) -> T {
	(head(q.rear, i) if i < length(q.rear) else head(q.front, length(q.front) - 1 - (i - length(q.rear)))) if 0 <= i && i < size(q) else q.rear.first
}

// The first k elements of l, turned over, are exactly acc.
rev_prefix :: pred(l: ^List($T), k: Zahl, acc: ^List($T)) -> bool {
	0 <= k && k <= length(l) && length(acc) == k && forall i in 0..<k :: head(acc, i) == head(l, k - 1 - i)
}

// a followed by b
joined :: pred(a, b: ^List($T)) -> ^List($T) { b if a == nil else {a.first, ..joined(a.rest, b)} }

joined_ok :: pred(a, b, r: ^List($T)) -> bool {
	length(r) == length(a) + length(b) && forall i in 0..<length(r) :: head(r, i) == (head(a, i) if i < length(a) else head(b, i - length(a)))
}
*/

// No clause here: the empty queue of Why3's `create ()` is the zero value, and odin-prover can't type a proc that only takes a
// typeid.
create :: proc($T: typeid) -> (result: Queue(T)) {
	return {}
}

// @Verif ensures size(q) == size(old(q)) + 1
// @Verif ensures item(q, size(old(q))) == x
// @Verif ensures forall i in 0..<size(old(q)) :: item(q, i) == item(old(q), i)
push :: proc(q: ^Queue($T), x: T) {
	if q.front == nil && q.rear == nil {
		q.rear = new_clone(List(T){x, nil})
	} else {
		q.front = new_clone(List(T){x, q.front})
	}
}

// @Verif requires q != nil && size(q) > 0 && q.rear != nil
// @Verif ensures result == item(q, 0)
peek :: proc(q: ^Queue($T)) -> (x: T) {
	return q.rear.first
}

/* @Verif
requires size(q) > 0 && q.rear != nil
ensures size(q) == size(old(q)) - 1
ensures result == item(old(q), 0)
ensures forall i in 0..<size(q) :: item(q, i) == item(old(q), i + 1)
*/
pop :: proc(q: ^Queue($T)) -> (x: T) {
	x = q.rear.first
	if q.rear.rest == nil {
		q.front, q.rear = nil, reverse(q.front)
	} else {
		q.rear = q.rear.rest
	}
	return
}

// @Verif ensures size(q) == 0 && q.front == nil && q.rear == nil
clear :: proc(q: ^Queue($T)) {
	q.front = nil
	q.rear = nil
}

// @Verif ensures is_empty(result) == (size(q) == 0)
copy :: proc(q: Queue($T)) -> (result: Queue(T)) {
	return q
}

// @Verif ensures result == (size(q) == 0)
is_empty :: proc(q: Queue($T)) -> bool {
	return q.front == nil && q.rear == nil
}

// @Verif requires size(q) <= max(int)
// @Verif ensures result == size(q)
length_of :: proc(q: Queue($T)) -> int {
	return count(q.front) + count(q.rear)
}

// @Verif requires 0 <= length(l)
// @Verif ensures result == length(l)
count :: proc(l: ^List($T)) -> (n: int) {
	for node := l; node != nil; node = node.rest do n += 1
	return
}

// @Verif ensures rev_prefix(old(l), length(old(l)), result)
reverse :: proc(l: ^List($T)) -> (result: ^List(T)) {
	n := count(l)
	k := 0
	/* @Verif
	invariant k <= n && rev_prefix(old(l), k, result)
	invariant k + length(node) == n
	invariant forall j in 0..<length(node) :: head(node, j) == head(l, k + j)
	*/
	for node := l; node != nil; node = node.rest {
		result = new_clone(List(T){node.first, result})
		k += 1
	}
	return
}

// @Verif ensures joined_ok(a, b, result)
append_list :: proc(a, b: ^List($T)) -> (result: ^List(T)) {
	if a == nil do return b
	return new_clone(List(T){a.first, append_list(a.rest, b)})
}

/* @Verif
// The invariant of Why3's abstract type: a queue that has entries has a rear to take them from.
requires q1.front == nil || q1.rear != nil
requires q2.front == nil || q2.rear != nil
ensures size(q1) == 0
ensures size(q2) == size(old(q2)) + size(old(q1))
ensures forall i in 0..<size(old(q1)) :: item(q2, size(old(q2)) + i) == item(old(q1), i)
ensures forall i in 0..<size(old(q2)) :: item(q2, i) == item(old(q2), i)
*/
transfer :: proc(q1, q2: ^Queue($T)) {
	if q2.rear == nil {
		q2.front = q1.front
		q2.rear = q1.rear
	} else {
		q2.front = append_list(q1.front, append_list(reverse(q1.rear), q2.front))
	}
	clear(q1)
}
