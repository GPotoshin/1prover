package verifythis_2018_array_based_queuing_lock_2

// VerifyThis 2018: array-based queuing lock, second solution (Why3 gallery,
// examples/verifythis_2018_array_based_queuing_lock_2.mlw).
//
// The ticket of the original is `type tick = { b: int; ghost v: int } invariant { 0 <= v /\ 0 <= b < k*n /\
// b = mod v (k*n) }`: b is the value that wraps and v the one that does not. fetch_and_add hands out the current ticket
// and increments; the queue of waiting threads is a ring of tickets, and a thread is next when its ticket is the head.
// The multi-threaded part of the original is a scheduler over a ghost model, so what is here is the ticket machinery
// and the two properties of the original's sequences of tickets, `consecutive` and `sorted`.

/* @Verif
// The ticket numbers of a wait queue are consecutive: every one is the one before plus one.
consecutive :: pred(l: []int) -> bool { forall i in 1..<len(l) :: l[i] == l[i - 1] + 1 }

// Strictly increasing.
increasing_ticks :: pred(l: []int) -> bool { forall i in 0..<len(l), j in i + 1..<len(l) :: l[i] < l[j] }

// Why3's consecutive_implies_sorted: consecutive tickets are in increasing order. (Left as a comment: with the
// wrapping of an int it is false, and odin-prover finds the input. The original's tickets are unbounded.)
// In the queue of the original, the head is the smallest ticket: the one that may hold the lock.
queue_ok :: pred(l: []int, count: Zahl) -> bool {
	0 <= count && count <= len(l) && consecutive(l) && count > 0 ==> increasing_ticks(l)
}
*/

// The ticket of the original, without the ghost: b wraps at k*n, v does not.
Tick :: struct {
	b: int,
	v: int,
}

// fetch_and_add: hand out the ticket, then move the counter on. Why3's ensures: v grows by one and the result is what
// the counter was.
// @Verif requires 0 < kn && 0 <= r.v && 0 <= r.b && r.b < kn
// @Verif ensures r.v == old(r.v) + 1
// @Verif ensures result.v == old(r.v) && result.b == old(r.b)
// @Verif ensures r.b == (old(r.b) + 1 if old(r.b) + 1 < kn else 0)
fetch_and_add :: proc(r: ^Tick, kn: int) -> (result: Tick) {
	result = {r.b, r.v}
	r.v += 1
	if r.b + 1 < kn {
		r.b += 1
	} else {
		r.b = 0
	}
	return
}

// The ring of waiting tickets: n places, first is the front, count the number in it.
Ring :: struct {
	first: int,
	count: int,
}

// @Verif requires 0 < n && n <= len(t) && 0 <= r.first && r.first < n && r.count < n
// @Verif ensures r.count == old(r.count) + 1
enqueue :: proc(t: []int, r: ^Ring, ticket: int, n: int) {
	i := r.first + r.count
	j := i
	for j >= n {
		j -= n
	}
	for j < 0 {
		j += n
	}
	t[j] = ticket
	r.count += 1
}

// @Verif requires 0 < n && n <= len(t) && 0 <= r.first && r.first < n && r.count > 0
// @Verif ensures r.count == old(r.count) - 1
dequeue :: proc(t: []int, r: ^Ring, n: int) -> (result: int) {
	if n <= 0 {
		return 0
	}
	result = t[r.first]
	r.first = 0 if r.first + 1 == n else r.first + 1
	r.count -= 1
	return
}

// The head of the queue, which is the ticket that may take the lock.
// @Verif requires 0 < n && n <= len(t) && 0 <= r.first && r.first < n && r.count > 0
head :: proc(t: []int, r: Ring, n: int) -> (result: int) {
	if n <= 0 {
		return 0
	}
	return t[r.first]
}

// take a ticket and wait in the queue: the ticket of this thread.
// @Verif requires 0 < n && n <= len(t) && 0 <= r.first && r.first < n && r.count < n && 0 < kn && 0 <= nxt.v && 0 <= nxt.b && nxt.b < kn
// @Verif ensures r.count == old(r.count) + 1
// @Verif ensures 0 <= result && result < n
acquire :: proc(t: []int, r: ^Ring, nxt: ^Tick, kn, n: int) -> (result: int) {
	tk := fetch_and_add(nxt, kn)
	result = tk.b % n
	enqueue(t, r, result, n)
	return
}

// @Verif requires 0 < n && n <= len(t) && 0 <= r.first && r.first < n && r.count > 0
// @Verif ensures r.count == old(r.count) - 1
release :: proc(t: []int, r: ^Ring, n: int) -> (result: int) {
	return dequeue(t, r, n)
}
