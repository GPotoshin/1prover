package mergesort_queue

import "core:fmt"

to_slice :: proc(q: ^List) -> []int {
	out := make([dynamic]int, context.temp_allocator)
	for n := q; n != nil; n = n.next {
		append(&out, n.value)
	}
	return out[:]
}

is_sorted_list :: proc(q: ^List) -> bool {
	for p := q; p != nil && p.next != nil; p = p.next {
		if p.value > p.next.value do return false
	}
	return true
}

// odin run test/toccata/mergesort_queue
main :: proc() {
	q := create()
	assert(is_empty_q(q))
	for x in ([]int{5, 2, 8, 1, 9, 1, 3}) {
		q = push(x, q)
	}
	assert(!is_empty_q(q))
	assert(len(to_slice(q)) == 7)
	assert(safe_peek(q) == 5)
	first, rest := safe_pop(q)
	assert(first == 5)
	assert(len(to_slice(rest)) == 6)
	q = rest

	q = mergesort(q)
	got := to_slice(q)
	fmt.println("sorted queue:", got)
	assert(len(got) == 6)
	for i in 1 ..< len(got) do assert(got[i - 1] <= got[i])
	assert(got[0] == 1 && got[5] == 9)

	// merge of two sorted queues through the public interface
	q1 := create()
	q2 := create()
	for x in ([]int{1, 4, 9}) do q1 = push(x, q1)
	for x in ([]int{2, 3, 10}) do q2 = push(x, q2)
	assert(is_sorted_list(q1) && is_sorted_list(q2))
	m := merge(q1, q2)
	got2 := to_slice(m)
	fmt.println("merged:", got2)
	assert(len(got2) == 6)
	for i in 1 ..< len(got2) do assert(got2[i - 1] <= got2[i])
	assert(got2[0] == 1 && got2[5] == 10)

	// empty and singleton
	e := create()
	e = mergesort(e)
	assert(is_empty_q(e))
	one := create()
	one = push(42, one)
	one = mergesort(one)
	assert(safe_peek(one) == 42 && len(to_slice(one)) == 1)

	// the order of a queue is the order of the pushes
	fifo := create()
	for x in ([]int{10, 20, 30}) do fifo = push(x, fifo)
	assert(safe_peek(fifo) == 10)
	v0, s0 := safe_pop(fifo)
	v1, s1 := safe_pop(s0)
	v2, s2 := safe_pop(s1)
	assert(v0 == 10 && v1 == 20 && v2 == 30)
	assert(is_empty_q(s2))
}
