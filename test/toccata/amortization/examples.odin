package amortization

import "core:fmt"

// Run it with
//	odin run test/toccata/amortization
// It counts the steps of the real queue, which the clauses in queue.odin only talk about.

main :: proc() {
	N :: 10
	q: Real_Queue
	steps := 0
	for i in 0..<N {
		q = real_push(i, q)
		steps += 1
	}
	most := 0
	for i in 0..<N {
		turned := 0
		if q.front == nil do for l := q.back; l != nil; l = l.next do turned += 1
		x: int
		x, q = real_pop(q)
		assert(x == i, "first in, first out")
		steps += 1 + turned
		most = max(most, 1 + turned)
	}
	assert(steps <= 3 * N)
	fmt.printfln("%d elements in and out: %d steps, not more than %d. The slowest pop took %d of them.", N, steps, 3 * N, most)
}
