package queue_two_lists

import "core:fmt"

// odin run test/toccata/queue_two_lists
main :: proc() {
	q := create(int)
	assert(is_empty(q) && length_of(q) == 0)

	push(&q, 1)
	assert(!is_empty(q) && length_of(q) == 1 && peek(&q) == 1)
	push(&q, 2)
	push(&q, 3)
	assert(length_of(q) == 3 && peek(&q) == 1)

	// Taking the last of the rear turns the front over into it.
	assert(pop(&q) == 1)
	assert(pop(&q) == 2)
	push(&q, 4)
	assert(pop(&q) == 3)
	assert(pop(&q) == 4)
	assert(is_empty(q) && length_of(q) == 0)

	// A longer run: in order out again.
	for i in 0..<100 do push(&q, i)
	assert(length_of(q) == 100)
	for i in 0..<50 {
		assert(peek(&q) == i)
		assert(pop(&q) == i)
	}
	for i in 100..<150 do push(&q, i)
	assert(length_of(q) == 100)
	for i in 50..<150 do assert(pop(&q) == i)
	assert(is_empty(q))

	// copy leaves the queue alone, and transfer empties one into the other.
	for i in 0..<3 do push(&q, i)
	c := copy(q)
	assert(length_of(c) == 3 && pop(&c) == 0 && length_of(q) == 3)
	other := create(int)
	push(&other, 7)
	transfer(&q, &other)
	assert(is_empty(q) && length_of(other) == 4)
	assert(pop(&other) == 7 && pop(&other) == 0 && pop(&other) == 1 && pop(&other) == 2)
	clear(&other)
	assert(is_empty(other) && length_of(other) == 0)

	fmt.println(1, 2, 3)
	assert(true)
}
