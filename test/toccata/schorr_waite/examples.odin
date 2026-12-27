package schorr_waite

import "core:fmt"

// odin run test/toccata/schorr_waite
main :: proc() {
	// a little graph with a cycle: 1 -> 2, 3 and 3 -> 1, so a walk without marks would not stop
	n1 := new(Node)
	n2 := new(Node)
	n3 := new(Node)
	n1^ = Node{nil, nil, false, false}
	n2^ = Node{nil, nil, false, false}
	n3^ = Node{nil, nil, false, false}
	n1.left, n1.right = n2, n3
	n2.left, n2.right = n3, n1
	n3.left, n3.right = n1, n2

	before := [3]Node{n1^, n2^, n3^}

	schorr_waite(n1)
	fmt.println(n1.mark, n2.mark, n3.mark)
	assert(n1.mark && n2.mark && n3.mark)

	// the structure of the graph is not changed
	assert(n1.left == n2 && n1.right == n3)
	assert(n2.left == n3 && n2.right == n1)
	assert(n3.left == n1 && n3.right == n2)

	// a chain, and a single node
	a := new(Node)
	b := new(Node)
	c := new(Node)
	a^ = Node{nil, nil, false, false}
	b^ = Node{nil, nil, false, false}
	c^ = Node{nil, nil, false, false}
	a.left, b.left, c.left = b, c, nil
	a.right, b.right, c.right = nil, nil, nil
	schorr_waite(a)
	assert(a.mark && b.mark && c.mark)

	solo := new(Node)
	solo^ = Node{nil, nil, false, false}
	schorr_waite(solo)
	assert(solo.mark)

	mark_one(solo)
	_ = before
	fmt.println("ok")
}
