package heap_guards

Node :: struct {
	next: ^Node `verif:"heap"`,
	mark: bool,
	data: int,
	kids: []^Node,
}

/* @Verif
requires a != nil && b == a && !a.mark
ensures a.next == a && b.mark && old(b.next) == old(a.next)
ensures heap_false_count(b.mark) == old(heap_false_count(a.mark)) - 1
*/
self_cycle :: proc(a, b: ^Node) {
	a.next = b
	p := a.next
	// @Verif label saved
	p.mark = true
	b.mark = true
	// @Verif assert !at(b.mark, saved) && a.mark
}

/* @Verif
requires a != nil && b != nil && a != b && a.data == b.data
ensures a.data == 42 && b.data == old(b.data)
*/
separate_nodes :: proc(a, b: ^Node) {
	a.data = 42
}

/* @Verif
requires a != nil && b != nil && !b.mark
ensures !b.mark
*/
possible_alias :: proc(a, b: ^Node) {
	p := a
	p.mark = true
}

/* @Verif
requires a != nil
ensures a.mark
*/
mark :: proc(a: ^Node) {
	a.mark = true
}

/* @Verif
requires a != nil && a == b && !b.mark
ensures b.mark
*/
via_call :: proc(a, b: ^Node) {
	mark(a)
}

/* @Verif
requires a != nil && a == b && !b.mark
ensures !b.mark
*/
stale_call :: proc(a, b: ^Node) {
	mark(a)
}

put :: proc(a, v: ^Node) {
	a.kids[0] = v
}

/* @Verif
requires a != nil && a == b && len(a.kids) >= 2
ensures b.kids[0] == b && b.kids[1] == old(a.kids[1])
*/
via_helper :: proc(a, b: ^Node) {
	put(a, b)
}

/* @Verif
requires a != nil && b != nil && a != b
requires len(a.kids) >= 2 && len(b.kids) >= 1
ensures b.kids[0] == old(b.kids[0])
*/
overlap :: proc(a, b: ^Node) {
	a.kids[1] = b
}

/* @Verif
requires a != nil && len(a.kids) > 0 && len(external) > 0
ensures external[0] == old(external[0])
*/
external_alias :: proc(a: ^Node, external: []^Node) {
	put(a, a)
}

/* @Verif
requires a != nil
ensures true
*/
bounds :: proc(a: ^Node) {
	a.kids[0] = a
}

// @Verif ensures true
nil_access :: proc(a: ^Node) {
	a.next = a
}

/* @Verif
requires a != nil && b == a && !b.mark
ensures !b.mark
*/
stale_loop :: proc(a, b: ^Node, n: int) {
	for _ in 0..<n {
		mark(a)
	}
}

/* @Verif
requires a != nil && b == a && !a.mark
ensures heap_false_count(a.mark) == old(heap_false_count(a.mark)) - 2
*/
double_count :: proc(a, b: ^Node) {
	a.mark = true
	b.mark = true
}

/* @Verif
requires a != nil && a.next != nil && a.next == b
ensures b.next == a && a.next == b
*/
back_edge :: proc(a, b: ^Node) {
	a.next.next = a
}

/* @Verif
requires a != nil && len(a.kids) > 0 && a.kids[0] != nil
ensures old(a.kids[0]).mark && a.kids[0] == nil
*/
nested_store :: proc(a: ^Node) {
	a.kids[0].mark = true
	a.kids[0] = nil
}

/* @Verif
requires a != nil && len(a.kids) > 0
ensures true
*/
detached :: proc(a: ^Node) {
	view := a.kids
	view[0] = a
}

/* @Verif
requires a != nil
ensures true
*/
whole_node :: proc(a: ^Node) {
	a^ = Node{}
}

main :: proc() {
	x, y := Node{}, Node{}
	self_cycle(&x, &x)
	assert(x.mark && x.next == &x)
	separate_nodes(&x, &y)
	assert(x.data == 42 && y.data == 0)
	x.mark = false
	possible_alias(&x, &x)
	assert(x.mark)
	x.mark = false
	via_call(&x, &x)
	assert(x.mark)
	x.mark = false
	stale_call(&x, &x)
	assert(x.mark)
	x.mark = false
	stale_loop(&x, &x, 2)
	assert(x.mark)
	cells: [3]^Node
	x.kids, y.kids = cells[:2], cells[1:]
	via_helper(&x, &x)
	assert(x.kids[0] == &x && y.kids[0] == nil)
	overlap(&x, &y)
	assert(y.kids[0] == &y)
	cells[0] = nil
	external_alias(&x, cells[:])
	assert(cells[0] == &x)
}
