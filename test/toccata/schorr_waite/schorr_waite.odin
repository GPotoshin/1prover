package schorr_waite

// The Schorr-Waite algorithm (Why3 gallery, examples/schorr_waite.mlw). It marks every node reachable from the root and
// changes no pointer of the graph, using no stack: `t` is the node looked at, `p` the one it comes from, and the left and
// right pointers of the nodes on the way back are reversed as it goes. `color` says whether the left subtree of the node is
// done with.

Node :: struct {
	left:  ^Node,
	right: ^Node,
	mark:  bool,
	color: bool,
}

/* @Verif
size :: pred(t: ^Node) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }
marked :: pred(t: ^Node) -> bool { t == nil || (t.mark && marked(t.left) && marked(t.right)) }
*/

// The loop of the original: three cases. Pop when t is nil or already marked and p is colored, swing when it is not, push
// when t still has to be looked at.
/* @Verif
requires root != nil
ensures root.mark
*/
schorr_waite :: proc(root: ^Node) {
	t := root
	p: ^Node
	/* @Verif
	invariant p == nil || p.mark
	*/
	for p != nil || (t != nil && !t.mark) {
		if t == nil || t.mark {
			if p.color {
				// pop: t takes the place of p, and p goes on to its right subtree
				q := t
				t = p
				p = p.right
				t.right = q
			} else {
				// swing: t goes to the right subtree, and the two children of p are swapped back
				q := t
				t = p.right
				p.right = p.left
				p.left = q
				p.color = true
			}
		} else {
			// push: p goes down to t, t to the left subtree, and p is marked
			q := p
			p = t
			t = t.left
			p.left = q
			p.mark = true
			p.color = false
		}
	}
}

/* @Verif
requires n != nil
ensures n.mark
*/
mark_one :: proc(n: ^Node) {
	n.mark = true
}
