package aqueue

import "core:fmt"

// The Why3 example vstte10_aqueue, problem 5 of the VSTTE 2010 competition: a queue as two lists, turned into one when
// the back grows longer than the front. Nothing is ever changed, so an old queue stays what it was.
// odin run test/toccata/aqueue
main :: proc() {
	// front = [10, 20], nothing at the back yet
	front := new_clone(List(int){10, new_clone(List(int){20, nil})})
	q := make_queue(front, 2, nil, 0)
	assert(first(q) == 10)
	old := q // a copy, and nothing below touches it

	q = without_first(q) // take the 10 out: front = [20]
	assert(q.front_count == 1 && first(q) == 20)
	q = with_last(q, 30) // let the 30 in at the back, which is now as long as the front
	assert(q.front_count == 1 && q.back_count == 1 && first(q) == 20)

	q = with_last(q, 40) // the back is longer, so it is turned and joined to the front
	assert(q.front_count == 3 && q.back_count == 0) // [20, 30, 40] in one list
	assert(first(q) == 20)
	q = without_first(q)
	assert(first(q) == 30)
	q = without_first(q)
	assert(first(q) == 40)

	assert(first(old) == 10 && old.front_count == 2) // the old queue is untouched
	q = without_first(q)
	assert(q.front == nil && q.back == nil) // and this one is empty again
	fmt.println("aqueue: [10, 20] then 30, 40 at the back gives 20, 30, 40; the old queue still begins with 10")
}
