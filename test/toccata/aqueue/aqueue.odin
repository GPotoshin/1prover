package aqueue

/*
A queue where every operation takes a constant number of steps on average, problem 5 of the VSTTE 2010 competition, after the proof in
Why3 by Jean-Christophe Filliâtre: https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_aqueue.en.html

What comes first is in 'front', and what was added last is at the beginning of 'back'. Nothing is ever changed, so an old queue stays what it was.
*/

List :: struct($T: typeid) {
	value: T,
	next: ^List(T),
}

// @Verif invariant front_count == length(front) && back_count == length(back) && back_count <= front_count
// @Verif invariant length(front) + length(back) <= max(int)
Queue :: struct($T: typeid) {
	front: ^List(T),
	front_count: int,
	back: ^List(T),
	back_count: int,
}

/* @Verif
length :: pred(l: ^List($T)) -> Nat { 0 if l == nil else 1 + length(l.next) }
joined :: pred(a, b: ^List($T)) -> ^List(T) { b if a == nil else &List(T){a.value, joined(a.next, b)} }
turned :: pred(l, onto: ^List($T)) -> ^List(T) { onto if l == nil else turned(l.next, &List(T){l.value, onto}) }

contents :: pred(q: Queue($T)) -> ^List(T) { joined(q.front, turned(q.back, nil)) }
*/

// @Verif ensures result == joined(a, turned(b, nil))
join_turned :: proc(a, b: ^List($T)) -> ^List(T) {
	if a != nil do return new_clone(List(T){a.value, join_turned(a.next, b)})
	result: ^List(T)
	for l := b; l != nil; l = l.next do result = new_clone(List(T){l.value, result})
	return result
}

// @Verif requires front_count == length(front) && back_count == length(back) && length(front) + length(back) <= max(int)
// @Verif ensures contents(result) == joined(front, turned(back, nil))
make_queue :: proc(front: ^List($T), front_count: int, back: ^List(T), back_count: int) -> Queue(T) {
	if back_count <= front_count do return {front, front_count, back, back_count}
	return {join_turned(front, back), front_count + back_count, nil, 0}
}

// @Verif requires contents(q) != nil
// @Verif ensures result == contents(q).value
first :: proc(q: Queue($T)) -> T { return q.front.value }

// @Verif requires contents(q) != nil
// @Verif ensures contents(result) == contents(q).next
without_first :: proc(q: Queue($T)) -> Queue(T) {
	return make_queue(q.front.next, q.front_count - 1, q.back, q.back_count)
}

// @Verif requires length(contents(q)) < max(int)
// @Verif ensures contents(result) == joined(contents(q), &List(T){x, nil})
with_last :: proc(q: Queue($T), x: T) -> Queue(T) {
	return make_queue(q.front, q.front_count, new_clone(List(T){x, q.back}), q.back_count + 1)
}
