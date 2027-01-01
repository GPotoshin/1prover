package verifythis_2017_tree_buffer

// VerifyThis 2017: tree buffer (Why3 gallery, examples/verifythis_2017_tree_buffer.mlw).
//
// Task 1 is the default buffer: a history bound h and a list xs, and `get` is the first h elements of xs.
// Task 2 is the caterpillar: xs are the newest elements in front, ys the older ones behind, and the buffer holds the
// first `ch` of xs ++ ys; the model b (a ghost in Why3) is a real field here, so the invariant of the type is the
// same equation between model and implementation. The real-time variant adds the to_delete queue of discarded lists,
// exactly as the original C++ code does it.
//
// Lists are the ^List of Odin, as Why3 has `list 'a`: see list_length and list_element, which are built in.

List :: struct($T: typeid) {
	value: T,
	next:  ^List(T),
}

/* @Verif
// The length of a ^List, which is length of the original. The built-in list_length is for slices.
len_l :: func(l: ^List(int)) -> int { decreases l   0 if l == nil else 1 + len_l(l.next) }

// take: the first n elements of a list, which is `take` of the original.
take_l :: func(n: int, l: ^List(int)) -> ^List(int) { decreases n
	nil if n <= 0 || l == nil else &List(int){l.value, take_l(n - 1, l.next)}
}

// push: a new element in front, which is Cons.
push_l :: func(x: int, l: ^List(int)) -> ^List(int) { &List(int){x, l} }

// join: a ++ b.
join_l :: func(a, b: ^List(int)) -> ^List(int) { decreases a
	b if a == nil else &List(int){a.value, join_l(a.next, b)}
}

// The model of a buffer: history h and the list xs. get takes the first h.
get_l :: func(b: Buf) -> ^List(int) { take_l(b.h, b.xs) }

// Position i of xs ++ ys, which is take (i+1) (xs ++ ys) minus the last one.
nth_of :: func(l: ^List(int), i: Zahl) -> int { decreases l   l.value if i <= 0 else nth_of(l.next, i - 1) }

nth_l :: func(xs, ys: ^List(int), i: Zahl) -> int {
	nth_of(xs, i) if i < len_l(xs) else nth_of(ys, i - len_l(xs))
}

take_join :: lemma(xs, ys: ^List(int), n: int) {
	requires 0 <= n && n <= len_l(xs)
	ensures take_l(n, join_l(xs, ys)) == take_l(n, xs)
	decreases xs
}

shorter_prefix :: lemma(xs, ys: ^List(int), n, m: int) {
	requires 0 <= n && n <= m && take_l(m, xs) == take_l(m, ys)
	ensures take_l(n, xs) == take_l(n, ys)
	decreases n
}

// The invariant of the record cat of the original: the buffer holds the first ch elements of xs ++ ys.
cat_ok :: pred(ch, xs_len: int, xs, ys: ^List(int), b: Buf) -> bool {
	0 <= xs_len && xs_len == len_l(xs) && xs_len < ch && b.h == ch &&
	take_l(ch, join_l(xs, ys)) == get_l(b) &&
	forall i in 0..<ch :: nth_l(xs, ys, i) == nth_of(b.xs, i)
}

// The same for the real-time buffer.
rt_ok :: pred(ch, xs_len: int, xs, ys: ^List(int), b: Buf) -> bool {
	0 <= xs_len && xs_len == len_l(xs) && xs_len < ch && b.h == ch &&
	forall i in 0..<ch :: nth_l(xs, ys, i) == nth_of(b.xs, i)
}
*/

// The model of the buffer, `type buf 'a = { h: int; xs: list 'a }` of the original.
Buf :: struct {
	h:  int,
	xs: ^List(int),
}

Cat :: struct {
	ch:     int,
	xs:     ^List(int),
	xs_len: int,
	ys:     ^List(int),
	b:      Buf, // the ghost model of the original, here a field
}

cons :: proc(x: $T, l: ^List(T)) -> ^List(T) {
	return new_clone(List(T){x, l})
}

// @Verif ensures result == take_l(n, l)
// @Verif decreases l
take :: proc(n: int, l: ^List(int)) -> ^List(int) {
	if n <= 0 || l == nil {
		return nil
	}
	return cons(l.value, take(n - 1, l.next))
}

// @Verif ensures result == join_l(a, b)
// @Verif decreases a
join :: proc(a, b: ^List(int)) -> ^List(int) {
	if a == nil {
		return b
	}
	return cons(a.value, join(a.next, b))
}

// The default implementation: empty, add and get.
// @Verif requires 0 < h
// @Verif ensures result.h == h && result.xs == nil
empty :: proc(h: int) -> (result: Buf) {
	return {h, nil}
}

// @Verif ensures result.h == old(b.h) && result.xs == push_l(x, old(b.xs))
add :: proc(x: int, b: Buf) -> (result: Buf) {
	return {b.h, cons(x, b.xs)}
}

// @Verif ensures result == get_l(b)
get :: proc(b: Buf) -> (result: ^List(int)) {
	return take(b.h, b.xs)
}

// Task 1: the caterpillar buffer.
// @Verif requires 0 < h
// @Verif ensures cat_ok(result.ch, result.xs_len, result.xs, result.ys, result.b) && result.b.h == h && result.b.xs == nil
cat_empty :: proc(h: int) -> (result: Cat) {
	return {h, nil, 0, nil, {h, nil}}
}

// @Verif requires cat_ok(c.ch, c.xs_len, c.xs, c.ys, c.b)
// @Verif ensures cat_ok(result.ch, result.xs_len, result.xs, result.ys, result.b)
// @Verif ensures result.b.h == old(c.b.h) && result.b.xs == push_l(x, old(c.b.xs))
cat_add :: proc(x: int, c: Cat) -> (result: Cat) {
	// @Verif use shorter_prefix(join_l(c.xs, c.ys), c.b.xs, c.ch - 1, c.ch)
	if c.xs_len == c.ch - 1 {
		// @Verif use take_join(c.xs, c.ys, c.ch - 1)
		return {c.ch, nil, 0, cons(x, c.xs), {c.b.h, cons(x, c.b.xs)}}
	}
	return {c.ch, cons(x, c.xs), 1 + c.xs_len, c.ys, {c.b.h, cons(x, c.b.xs)}}
}

// @Verif requires cat_ok(c.ch, c.xs_len, c.xs, c.ys, c.b)
// @Verif ensures result == get_l(c.b)
cat_get :: proc(c: Cat) -> (result: ^List(int)) {
	return take(c.ch, join(c.xs, c.ys))
}

// Task 2: the real-time buffer, with the queue of lists to delete. Why3 has `val to_delete: Q.t (list elt)` as a global;
// here the queue is a stack of lists passed in, which is all process_queue needs.
Queue :: struct {
	items: ^List(^List(int)),
	count: int,
}

// @Verif requires 0 < h
// @Verif ensures result.h == h && result.xs == nil
rt_empty :: proc(h: int) -> (result: Buf) {
	return {h, nil}
}

// @Verif requires 0 < ch && b.h == ch && len_l(xs) + len_l(ys) >= ch
// @Verif ensures result == take_l(ch, join_l(xs, ys))
rt_get :: proc(ch: int, xs, ys: ^List(int), b: Buf) -> (result: ^List(int)) {
	return take(ch, join(xs, ys))
}

// @Verif requires q != nil
de_allocate :: proc(l: ^List(int), q: ^Queue) {
	if l != nil {
		q.items = cons(l.next, q.items)
		q.count += 1
	}
}

// @Verif requires q != nil
process_queue :: proc(q: ^Queue) {
	if q.items != nil {
		l := q.items.value
		q.items = q.items.next
		q.count -= 1
		de_allocate(l, q)
	}
	if q.items != nil {
		l := q.items.value
		q.items = q.items.next
		q.count -= 1
		de_allocate(l, q)
	}
}

// @Verif requires c != nil && q != nil
// @Verif requires rt_ok(c.ch, c.xs_len, c.xs, c.ys, c.b) && c.xs_len == c.ch - 1
// @Verif ensures rt_ok(c.ch, c.xs_len, c.xs, c.ys, c.b) && c.b.h == old(c.b.h)
rt_add_full :: proc(x: int, c: ^Cat, q: ^Queue) {
	process_queue(q)
	q.items = cons(c.ys, q.items)
	q.count += 1
	c.ys = cons(x, c.xs)
	c.xs = nil
	c.xs_len = 0
	c.b = Buf{c.b.h, cons(x, c.b.xs)}
}
