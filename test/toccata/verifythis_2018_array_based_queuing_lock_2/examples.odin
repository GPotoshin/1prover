package verifythis_2018_array_based_queuing_lock_2

import "core:fmt"

// odin run test/toccata/verifythis_2018_array_based_queuing_lock_2
main :: proc() {
	n := 4
	kn := 16
	queue := make([]int, n)
	defer delete(queue)
	r := Ring{}

	// one thread after the other takes a ticket, as fetch_and_add hands them out
	nxt := Tick{b = 0, v = 0}
	t0 := acquire(queue, &r, &nxt, kn, n)
	t1 := acquire(queue, &r, &nxt, kn, n)
	t2 := acquire(queue, &r, &nxt, kn, n)
	fmt.println("tickets", t0, t1, t2, "next v", nxt.v, "b", nxt.b)
	assert(t0 == 0 && t1 == 1 && t2 == 2)
	assert(nxt.v == 3 && nxt.b == 3)

	// the queue is consecutive, and the head is the smallest ticket
	assert(queue[0] + 1 == queue[1] && queue[1] + 1 == queue[2])
	assert(head(queue, r, n) == 0)

	// releasing gives the tickets back in order
	first := release(queue, &r, n)
	second := release(queue, &r, n)
	assert(first == 0 && second == 1)
	fmt.println("released", first, second, "left", r.count)
	assert(r.count == 1)

	// the ticket wraps at k * n, and v does not
	w := Tick{b = kn - 1, v = kn - 1}
	last := fetch_and_add(&w, kn)
	assert(last.b == kn - 1 && w.b == 0 && w.v == kn)
}
