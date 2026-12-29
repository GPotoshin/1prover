package verifythis_2017_tree_buffer

import "core:fmt"

// The number of cons cells of a ^List.
length :: proc(l: ^List(int)) -> int {
	n := 0
	for p := l; p != nil; p = p.next {
		n += 1
	}
	return n
}

// The list of ints of a ^List, from the front.
to_slice :: proc(l: ^List(int)) -> []int {
	n := length(l)
	out := make([]int, n)
	p := l
	for i in 0..<n {
		out[i] = p.value
		p = p.next
	}
	return out
}

// odin run test/toccata/verifythis_2017_tree_buffer
main :: proc() {
	// the default buffer: h = 3, add 1, 2, 3, 4 and get the first 3 of the history
	b := empty(3)
	for x in ([]int{1, 2, 3, 4}) {
		b = add(x, b)
	}
	first := to_slice(get(b))
	fmt.println("buffer", first)
	assert(len(first) == 3 && first[0] == 4 && first[1] == 3 && first[2] == 2)
	delete(first)

	// the caterpillar: ch = 3
	c := cat_empty(3)
	c = cat_add(1, c)
	c = cat_add(2, c)
	c = cat_add(3, c)
	got := to_slice(cat_get(c))
	fmt.println("caterpillar", got)
	assert(len(got) == 3 && got[0] == 3 && got[1] == 2 && got[2] == 1)
	delete(got)

	// and it wraps over to ys when xs is full
	c = cat_add(4, c)
	c = cat_add(5, c)
	got = to_slice(cat_get(c))
	fmt.println("after wrap", got)
	assert(len(got) == 3 && got[0] == 5 && got[1] == 4 && got[2] == 3)
	delete(got)

	// the real-time one deletes two conses per add
	q := Queue{}
	r := rt_empty(2)
	for x in ([]int{1, 2, 3}) {
		q.items = cons((^List(int))(nil), q.items) // a discarded list
		q.count += 1
	}
	process_queue(&q)
	fmt.println("queue left", q.count)
	assert(q.count == 1)
	assert(len(to_slice(rt_get(r.h, nil, cons(1, cons(2, nil)), r))) == 2)

	// On rollover the new ys must include the previous xs.
	rt_add_full(6, &c, &q)
	got = to_slice(rt_get(c.ch, c.xs, c.ys, c.b))
	assert(len(got) == 3 && got[0] == 6 && got[1] == 5 && got[2] == 4)
	delete(got)
}
