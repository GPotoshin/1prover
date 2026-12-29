package schorr_waite_via_recursion

import "core:fmt"

// odin run test/toccata/schorr_waite_via_recursion
main :: proc() {
	mk :: proc(n: int) -> [dynamic]^Node {
		return make([dynamic]^Node, n)
	}

	// a tree of one node with two children, and the second one has a child of its own
	leaf := new(Node)
	leaf^ = Node{mk(0), false, -1}
	sink := new(Node)
	sink^ = Node{mk(0), false, -1}
	right := new(Node)
	right^ = Node{mk(1), false, -1}
	right.kids[0] = sink
	root := new(Node)
	root^ = Node{mk(2), false, -1}
	root.kids[0], root.kids[1] = leaf, right

	schorr_waite(root)
	fmt.println(root.black, leaf.black, right.black, sink.black)
	assert(root.black && leaf.black && right.black && sink.black)

	// the shape of the block is what it was
	assert(len(root.kids) == 2 && root.kids[0] == leaf && root.kids[1] == right)
	assert(len(right.kids) == 1 && right.kids[0] == sink)
	assert(len(leaf.kids) == 0)

	// a graph with a cycle: 1 -> 2 -> 3 -> 1
	a := new(Node)
	b := new(Node)
	c := new(Node)
	a^ = Node{mk(1), false, -1}
	b^ = Node{mk(1), false, -1}
	c^ = Node{mk(1), false, -1}
	a.kids[0] = b
	b.kids[0] = c
	c.kids[0] = a

	schorr_waite(a)
	assert(a.black && b.black && c.black)
	assert(a.kids[0] == b && b.kids[0] == c && c.kids[0] == a)

	// a node without children is marked and left alone
	solo := new(Node)
	solo^ = Node{mk(0), false, -1}
	schorr_waite(solo)
	assert(solo.black && solo.pos == -1)

	// Three children, a shared descendant and a back edge.
	wide, shared, last := Node{mk(3), false, -1}, Node{mk(1), false, -1}, Node{mk(1), false, -1}
	wide.kids[0], wide.kids[1], wide.kids[2] = &shared, nil, &last
	shared.kids[0], last.kids[0] = &wide, &shared
	schorr_waite(&wide)
	assert(wide.black && shared.black && last.black)
	assert(wide.kids[0] == &shared && wide.kids[1] == nil && wide.kids[2] == &last)
	assert(shared.kids[0] == &wide && last.kids[0] == &shared)

	fmt.println("ok")
}
