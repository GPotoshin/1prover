package schorr_waite_via_recursion

// Schorr-Waite, proved via recursion (Why3 gallery, examples/schorr_waite_via_recursion.mlw). A node is a block of children:
// the original reads and writes them through an accessor indexed 0 .. block_size-1. A node is white (never reached) or
// black, and black remembers which child is being walked (`pos`, -1 when none is). `body` does one move of the loop, `aux`
// is the descent, and `stop` is the original's `Stop` exception.

Node :: struct {
	kids:  [dynamic]^Node,
	black: bool,
	pos:   int, // the child being walked, -1 for Black None such as White is never black
}

Marking :: struct {
	t:    ^Node,
	p:    ^Node,
	stop: bool,
}

/* @Verif
black :: pred(x: ^Node) -> bool { x != nil && x.black }
size :: pred(x: ^Node) -> Nat { 0 if x == nil else 1 + child_size(x, 0) }
child_size :: pred(x: ^Node, i: int) -> Nat {
	decreases len(x.kids) - i
	0 if x == nil || i >= len(x.kids) else size(x.kids[i]) + child_size(x, i + 1)
}
*/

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
ensures true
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
decreases size(m.t)
ensures m.t == nil || m.t.black
*/
aux :: proc(m: ^Marking) {
	if m.t == nil || m.t.black || m.stop do return
	s := block_size(m.t)
	body(m) // mark, and push when it has children
	if s != 0 {
		aux(m) // the first child
		body(m) // swing
		aux(m) // the next child
		body(m) // pop, which goes back to where the descent came from
	}
}

/* @Verif
requires root != nil
ensures root.black
*/
schorr_waite :: proc(root: ^Node) {
	m := Marking{root, nil, false}
	aux(&m)
}
