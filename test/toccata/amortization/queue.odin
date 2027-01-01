package amortization

/*
The queue that the numbers in amortization.odin are about: new elements go to the front of 'back', and when 'front' is
empty then all of 'back' is turned around. That takes as many steps as there are elements in it, and each of them has
saved a credit when it was pushed. So the credits are the length of 'back'.
*/

List :: struct {
	value: int,
	next: ^List,
}

Real_Queue :: struct {
	front, back: ^List,
}

/* @Verif
ghost steps: Zahl

length :: func(l: ^List) -> Nat { decreases l  0 if l == nil else 1 + length(l.next) }
joined :: func(a, b: ^List) -> ^List { decreases a  b if a == nil else &List{a.value, joined(a.next, b)} }
turned :: func(l, onto: ^List) -> ^List { decreases l  onto if l == nil else turned(l.next, &List{l.value, onto}) }

contents :: func(q: Real_Queue) -> ^List { joined(q.front, turned(q.back, nil)) }
size     :: func(q: Real_Queue) -> Nat { length(q.front) + length(q.back) }
credits  :: func(q: Real_Queue) -> Nat { length(q.back) }

joined_nil :: lemma(l: ^List) { ensures joined(l, nil) == l }
joined_joined :: lemma(a, b, c: ^List) { ensures joined(joined(a, b), c) == joined(a, joined(b, c)) }
turned_joined :: lemma(l, a, b: ^List) { ensures turned(l, joined(a, b)) == joined(turned(l, a), b) }
length_turned :: lemma(l, onto: ^List) { ensures length(turned(l, onto)) == length(l) + length(onto) }
*/

/* @Verif
ensures result == turned(list, nil)
ensures steps == old(steps) + length(list)
*/
turn_around :: proc(list: ^List) -> ^List {
	result: ^List
	/* @Verif
	*/
	for l := list; l != nil; l = l.next {
		result = new_clone(List{l.value, result})
		// @Verif ghost steps += 1
	}
	return result
}

/* @Verif
ensures contents(r) == joined(contents(q), &List{x, nil})
ensures size(r) == size(q) + 1 && credits(r) == credits(q) + 1
ensures steps == old(steps) + 1
*/
real_push :: proc(x: int, q: Real_Queue) -> (r: Real_Queue) {
	// @Verif ghost steps += 1
	return Real_Queue{q.front, new_clone(List{x, q.back})}
}

/* @Verif
requires size(q) > 0
ensures contents(q) == &List{x, contents(r)}
ensures size(r) == size(q) - 1 && credits(r) <= credits(q)
ensures steps == old(steps) + 1 + credits(q) - credits(r)
*/
real_pop :: proc(q: Real_Queue) -> (x: int, r: Real_Queue) {
	r = q
	if r.front == nil {
		r.front = turn_around(r.back)
		r.back = nil
	}
	// @Verif ghost steps += 1
	x = r.front.value
	r.front = r.front.next
	return
}

// Every element is pushed, turned around and popped once.
/* @Verif
requires n >= 0
ensures steps <= old(steps) + Zahl(3) * n
*/
real_client :: proc(n: int) {
	q: Real_Queue
	/* @Verif
	invariant size(q) == k && credits(q) == k
	*/
	for k in 0..<n do q = real_push(42, q)
	/* @Verif
	invariant size(q) == n - k
	invariant steps == old(steps) + 2 * Zahl(n) + k - credits(q)
	*/
	for k in 0..<n do _, q = real_pop(q)
}
