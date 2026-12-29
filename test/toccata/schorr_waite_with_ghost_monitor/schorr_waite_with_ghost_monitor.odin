package schorr_waite_with_ghost_monitor

// Schorr-Waite with a ghost monitor (Why3 gallery, examples/schorr_waite_with_ghost_monitor.mlw). The original splits the
// marking into `step`, which does one move of the loop and is a state machine on `pc`, and `recursive_monitor`, which calls
// `step` three times around two recursive calls, so the traversal reads like a recursive descent. The ghost sets (`graph`,
// `gray`) and the `fset` reasoning of the original cannot be said here; the code is the original's.

Node :: struct {
	left:  ^Node `verif:"heap"`,
	right: ^Node,
	mark:  bool,
	color: bool,
}

// The pc, t and p of the original: 0 before the work, 1 in the loop, 2 when it is over.
Marking :: struct {
	pc: int,
	t:  ^Node,
	p:  ^Node,
}

// One move of the loop: initialize, then pop, swing or push.
/* @Verif
requires m != nil && root != nil
ensures old(m.pc) == 0 ==> m.pc == 1 && m.t == root && m.p == nil
ensures old(m.pc) == 1 && old(m.t) != nil && !old(m.t.mark) ==>
	m.pc == 1 && m.p == old(m.t) && m.p.mark && !m.p.color && m.p.left == old(m.p) &&
	heap_false_count(root.mark) < old(heap_false_count(root.mark))
ensures old(m.pc) == 1 && (old(m.t) == nil || old(m.t.mark)) && old(m.p) != nil && !old(m.p.color) ==>
	m.pc == 1 && m.p == old(m.p) && m.p.color && m.p.right == old(m.p.left)
ensures old(m.pc) == 1 && (old(m.t) == nil || old(m.t.mark)) && old(m.p) != nil && old(m.p.color) ==>
	m.pc == 1 && m.t == old(m.p) && m.p == old(m.p.right)
ensures heap_false_count(root.mark) <= old(heap_false_count(root.mark))
ensures forall v: ^Node :: v != nil && old(v.mark) ==> v.mark &&
	((v != old(m.p) || old(m.pc) != 1 || (old(m.t) != nil && !old(m.t.mark))) ==> v.color == old(v.color) && v.left == old(v.left) && v.right == old(v.right))
*/
step :: proc(m: ^Marking, root: ^Node) {
	if m.pc == 0 {
		// t = root; p = null; pc = 1
		m.t = root
		m.p = nil
		m.pc = 1
	} else if m.pc == 1 {
		if m.p != nil || (m.t != nil && !m.t.mark) {
			if m.t == nil || m.t.mark {
				if m.p.color {
					// pop: q = t, t = p, p = p->r, t->r = q
					q := m.t
					m.t = m.p
					m.p = m.p.right
					m.t.right = q
				} else {
					// swing: q = t, t = p->r, p->r = p->l, p->l = q, p->c = 1
					q := m.t
					m.t = m.p.right
					m.p.right = m.p.left
					m.p.left = q
					m.p.color = true
				}
			} else {
				// push: q = p, p = t, t = t->l, p->l = q, p->m = 1, p->c = 0
				q := m.p
				m.p = m.t
				m.t = m.t.left
				m.p.left = q
				m.p.mark = true
				m.p.color = false
			}
		} else {
			m.pc = 2
		}
	}
}

// The recursive monitor of the original: mark the top node, go down the left subtree, swing, go down the right one, pop.
/* @Verif
requires m != nil && root != nil
requires m.pc == 1
decreases heap_false_count(root.mark)
ensures m.pc == 1 && m.t == old(m.t) && m.p == old(m.p)
ensures m.t == nil || m.t.mark
ensures heap_false_count(root.mark) <= old(heap_false_count(root.mark))
ensures forall v: ^Node :: v != nil && old(v.mark) ==> v.mark &&
	v.color == old(v.color) && v.left == old(v.left) && v.right == old(v.right)
*/
monitor :: proc(m: ^Marking, root: ^Node) {
	if m.t == nil || m.t.mark do return
	step(m, root) // push
	monitor(m, root)
	step(m, root) // swing
	monitor(m, root)
	step(m, root) // pop
}

/* @Verif
requires root != nil
ensures root.mark
*/
schorr_waite :: proc(root: ^Node) {
	m := Marking{0, nil, nil}
	step(&m, root) // initialize
	monitor(&m, root)
	step(&m, root) // exit
}
