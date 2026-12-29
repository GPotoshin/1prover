package schorr_waite_via_recursion

// Schorr-Waite, proved via recursion (Why3 gallery, examples/schorr_waite_via_recursion.mlw). A node is a block of children:
// the original reads and writes them through an accessor indexed 0 .. block_size-1. A node is white (never reached) or
// black, and black remembers which child is being walked (`pos`, -1 when none is). `body` does one move of the loop, `aux`
// is the descent, and `stop` is the original's `Stop` exception.

Node :: struct {
	kids:  [dynamic]^Node `verif:"heap"`,
	black: bool,
	pos:   int, // the child being walked, -1 for Black None such as White is never black
}

Marking :: struct {
	t:    ^Node,
	p:    ^Node,
	stop: bool,
}

block_size :: proc(x: ^Node) -> int {
	return len(x.kids)
}

get_acc :: proc(x: ^Node, i: int) -> ^Node {
	return x.kids[i]
}

set_acc :: proc(x: ^Node, i: int, v: ^Node) {
	x.kids[i] = v
}

// One move of the loop: mark and continue, push, swing or pop.
/* @Verif
requires m != nil
requires !m.stop && (m.p == nil || (m.t != nil && !m.t.black) ||
	(m.p.black && 0 <= m.p.pos && m.p.pos < len(m.p.kids)))
ensures old(m.t) != nil && !old(m.t.black) ==>
	!m.stop && old(m.t).black && heap_false_count(m.t.black) < old(heap_false_count(m.t.black)) &&
	(len(old(m.t).kids) > 0 ==> m.p == old(m.t) && m.p.pos == 0) &&
	(len(old(m.t).kids) == 0 ==> m.t == old(m.t) && m.p == old(m.p))
ensures (old(m.t) == nil || old(m.t.black)) && old(m.p) != nil ==>
	!m.stop && (old(m.p.pos) + 1 == len(old(m.p).kids) ==> m.t == old(m.p)) &&
	(old(m.p.pos) + 1 < len(old(m.p).kids) ==> m.p == old(m.p) && m.p.pos == old(m.p.pos) + 1)
ensures forall v: ^Node :: v != nil && old(v.black) ==> v.black && ((v != old(m.p) || (old(m.t) != nil && !old(m.t.black))) ==> v.pos == old(v.pos))
ensures heap_false_count(m.t.black) <= old(heap_false_count(m.t.black))
*/
body :: proc(m: ^Marking) {
	if m.stop do return
	// the original raises Stop here, which is what ends the loop
	if m.p == nil && (m.t == nil || m.t.black) {
		m.stop = true
		return
	}
	if m.t == nil || m.t.black {
		// the node looked at is done with, so p decides
		idx := m.p.pos
		n := idx + 1
		if n == block_size(m.p) {
			// pop: t takes the place of p, p goes on to the child it came from, and t's child is what t was
			q := m.t
			m.t = m.p
			m.p = get_acc(m.p, idx)
			set_acc(m.t, idx, q)
		} else {
			// swing: t goes to the next child, and the two children of p are swapped
			q := m.t
			m.t = get_acc(m.p, n)
			set_acc(m.p, n, get_acc(m.p, idx))
			set_acc(m.p, idx, q)
			m.p.pos = n
		}
	} else {
		// mark and push: p goes down to t, and t goes to its first child
		s := block_size(m.t)
		if s == 0 {
			m.t.black = true
			m.t.pos = -1
			return
		}
		q := m.p
		m.p = m.t
		m.t = get_acc(m.t, 0)
		set_acc(m.p, 0, q)
		m.p.black = true
		m.p.pos = 0
	}
}

// The descent: mark the top node, walk the children of it, come back up.
/* @Verif
requires m != nil
requires !m.stop
decreases heap_false_count(m.t.black)
ensures m.t == old(m.t) && m.p == old(m.p) && !m.stop
ensures m.t == nil || m.t.black
ensures forall v: ^Node :: v != nil && old(v.black) ==> v.black && v.pos == old(v.pos)
ensures heap_false_count(m.t.black) <= old(heap_false_count(m.t.black))
*/
aux :: proc(m: ^Marking) {
	if m.t == nil || m.t.black do return
	node, parent := m.t, m.p
	s := block_size(node)
	body(m)
	// Every child needs a swing or a pop, including for nonbinary nodes.
	/* @Verif
	invariant !m.stop && node.black
	invariant i < s ==> m.p == node && node.pos == i
	invariant i == s ==> m.t == node
	invariant heap_false_count(node.black) < old(heap_false_count(node.black))
	invariant forall v: ^Node :: v != nil && old(v.black) ==> v.black && v.pos == old(v.pos)
	*/
	for i in 0..<s {
		aux(m)
		body(m)
	}
	// A second view of a child array may overlap the saved parent slot.
	m.p = parent
}

/* @Verif
requires root != nil
ensures root.black
*/
schorr_waite :: proc(root: ^Node) {
	m := Marking{root, nil, false}
	aux(&m)
}
