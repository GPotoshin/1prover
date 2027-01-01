package same_fringe

// Same fringe (Why3 gallery, examples/same_fringe.mlw). Two binary trees have the same fringe when their in-order traversals
// are the same list. The original does not build the lists: it enumerates the left spine of a tree as a stack of (element,
// right subtree) pairs and compares the two enumerations step by step.

Tree :: struct {
	left:  ^Tree,
	value: int,
	right: ^Tree,
}

// Done is nil; Next x r e is the element x, then the elements of r, then those of e.
Enum :: struct {
	value: int,
	right: ^Tree,
	next:  ^Enum,
}

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else 1 + size(t.left) + size(t.right) }
enum_size :: func(e: ^Enum) -> Nat { 0 if e == nil else 1 + size(e.right) + enum_size(e.next) }
is_one :: func(x, y: int) -> Nat { 1 if x == y else 0 }

// the elements of a tree, in order, as an index-based list
nth_in_order :: func(t: ^Tree, i: int) -> int {
	0 if t == nil else
	(nth_in_order(t.left, i) if i < size(t.left) else
	 (t.value if i == size(t.left) else nth_in_order(t.right, i - size(t.left) - 1)))
}
// the elements still to come out of an enumeration
nth_enum :: func(e: ^Enum, i: int) -> int {
	0 if e == nil else
	(e.value if i <= 0 else
	 (nth_in_order(e.right, i - 1) if i <= size(e.right) else nth_enum(e.next, i - 1 - size(e.right))))
}
enum_length :: func(e: ^Enum) -> Nat { 0 if e == nil else 1 + size(e.right) + enum_length(e.next) }
same_elements :: pred(t1, t2: ^Tree) -> bool {
	size(t1) == size(t2) && forall i in 0..<size(t1) :: nth_in_order(t1, i) == nth_in_order(t2, i)
}
*/

// The enum of t (`spine`, with the left spine of t walked), prepended to the enum e.
/* @Verif
decreases size(t)
ensures enum_length(result) == enum_length(e) + size(t)
ensures forall i in 0..<enum_length(result) :: nth_enum(result, i) == (nth_enum(e, i - size(t)) if i >= size(t) else nth_in_order(t, i))
*/
spine :: proc(t: ^Tree, e: ^Enum) -> ^Enum {
	if t == nil do return e
	return spine(t.left, new_clone(Enum{t.value, t.right, e}))
}

/* @Verif
decreases enum_length(e1)
ensures result == (enum_length(e1) == enum_length(e2) && forall i in 0..<enum_length(e1) :: nth_enum(e1, i) == nth_enum(e2, i))
*/
eq_enum :: proc(e1, e2: ^Enum) -> bool {
	if e1 == nil do return e2 == nil
	if e2 == nil do return false
	// @Verif assert nth_enum(e1, 0) == e1.value && nth_enum(e2, 0) == e2.value
	if e1.value != e2.value do return false
	a, b := spine(e1.right, e1.next), spine(e2.right, e2.next)
	// @Verif assert forall i in 0..<enum_length(a) :: nth_enum(a, i) == nth_enum(e1, i + 1)
	// @Verif assert forall i in 0..<enum_length(b) :: nth_enum(b, i) == nth_enum(e2, i + 1)
	return eq_enum(a, b)
}

/* @Verif
ensures result == same_elements(t1, t2)
*/
same_fringe :: proc(t1, t2: ^Tree) -> bool {
	return eq_enum(spine(t1, nil), spine(t2, nil))
}

/* @Verif
ensures result != nil ==> result.value == x
*/
leaf :: proc(x: int) -> ^Tree {
	return new_clone(Tree{nil, x, nil})
}
