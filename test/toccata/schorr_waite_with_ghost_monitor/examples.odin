package schorr_waite_with_ghost_monitor

import "core:fmt"

// odin run test/toccata/schorr_waite_with_ghost_monitor
main :: proc() {
	// a graph with cycles both ways: 1 <-> 2 <-> 3, and 1 -> 3
	n1 := new(Node)
	n2 := new(Node)
	n3 := new(Node)
	n1^ = Node{nil, nil, false, false}
	n2^ = Node{nil, nil, false, false}
	n3^ = Node{nil, nil, false, false}
	n1.left, n1.right = n2, n3
	n2.left, n2.right = n1, n3
	n3.left, n3.right = n2, n1

	schorr_waite(n1)
	fmt.println(n1.mark, n2.mark, n3.mark)
	assert(n1.mark && n2.mark && n3.mark)

	// the pointers of the graph are the ones it had
	assert(n1.left == n2 && n1.right == n3)
	assert(n2.left == n1 && n2.right == n3)
	assert(n3.left == n2 && n3.right == n1)

	// a tree of seven nodes: 1 (2 (4, 5), 3 (6, 7))
	nodes: [7]^Node
	for i in 0 ..< 7 do nodes[i] = new(Node)
	for i in 0 ..< 7 do nodes[i]^ = Node{nil, nil, false, false}
	nodes[0].left, nodes[0].right = nodes[1], nodes[2]
	nodes[1].left, nodes[1].right = nodes[3], nodes[4]
	nodes[2].left, nodes[2].right = nodes[5], nodes[6]

	schorr_waite(nodes[0])
	for n in nodes do assert(n.mark)
	assert(nodes[0].left == nodes[1] && nodes[0].right == nodes[2])
	assert(nodes[2].left == nodes[5] && nodes[2].right == nodes[6])

	// the step machine on its own: pc 0 sets t and p, then pc becomes 1
	m := Marking{0, nil, nil}
	step(&m, nodes[0])
	assert(m.pc == 1 && m.t == nodes[0] && m.p == nil)

	fmt.println("ok")
}
