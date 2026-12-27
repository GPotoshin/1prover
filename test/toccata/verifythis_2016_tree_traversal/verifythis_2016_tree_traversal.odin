package verifythis_2016_tree_traversal

/*
VerifyThis 2016, challenge 3 (Binary Tree Traversal), translated from the Why3 gallery entry
https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2016_tree_traversal.en.html

The original keeps two things apart: the shape of the tree, a `treel` (a `tree loc`, a tree of places that is only ever
looked at), and the memory, `pmem = map kind (map loc loc)` plus the marks, which the walk changes in place. A place is a
`loc`, and -1 is its `null`. The same two things are here: `Shape` is the `treel`, which every procedure gets as an
argument the way the original passes it as a ghost one, and the three slices `left`, `right` and `parent` are the three
maps of the memory.

The walk over it (`markTree`) and its step (`bloc`) are the code of the entry: no recursion and no extra stack, because
when the walk leaves a node it rotates the node -- its left side becomes the right one, the right one the parent and the
parent the left one -- so that the parent pointers lead back to where the walk came from. A node is marked while the walk
is at it, and when the walk is over the rotations have put the memory back the way it was.

The proof of the original is about snapshots of the memory (`memo0` .. `memo4` in every frame of its recursion), which
`rotated`, `bloc_rel` and `rec_rel` compare two states with, and about `is_stack` and `stack_size`. A slice can be
compared with its `old` self, which gives the `unchanged` half of the specification and the side of `was_marked` that says
that no mark is taken away; the rest is in FRICTIONS.md.

The original writes the same walk out twice: with the recursion of the host language, and with the recursion as a ghost
stack of frames (`opening`, `closing`, `continuing`). `in_order` at the end is the walk of the challenge itself -- the
elements come out in order -- with that stack as data.
*/

// TreeShape's `phase`: GoLeft -> GoRight -> GoBack -> GoLeft, and Finish stays where it is.
GO_LEFT :: 0
GO_RIGHT :: 1
GO_BACK :: 2
FINISH :: 3

// The original's `treel = tree loc`: the shape of a tree of places. Its nodes are not the memory's nodes, they say which
// place sits where, which is what `is_tree` puts together with the pointers of the memory.
Shape :: struct {
	place: int,
	left:  ^Shape,
	right: ^Shape,
}

// A frame of the in-order walk: a place whose left side was walked and whose own element and right side are still to come.
Frames :: struct {
	shape: ^Shape,
	next:  ^Frames,
}

/* @Verif
next_phase :: pred(ph: int) -> int { FINISH if ph == GO_BACK else ph + 1 }

// Every pointer of the memory is a place of it or null.
is_memory :: pred(left, right, parent: []int, mark: []bool) -> bool {
	len(right) == len(left) && len(parent) == len(left) && len(mark) == len(left) &&
	forall i in 0..<len(left) :: -1 <= left[i] && left[i] < len(left) && -1 <= right[i] && right[i] < len(left) &&
		-1 <= parent[i] && parent[i] < len(left)
}

// `is_tree memo t c p`: the shape t is the tree at place c, whose parent is p -- a node has both of its sides or none of
// them, and the sides of the shape are the pointers of the memory and lead back to it.
is_tree :: pred(left, right, parent: []int, s: ^Shape, c, p: int) -> bool {
	(s == nil && c < 0) if s == nil || c < 0 else
	(0 <= c && c < len(left) && s.place == c && parent[c] == p &&
	 ((left[c] < 0 && right[c] < 0) || (0 <= left[c] && left[c] < len(left) && 0 <= right[c] && right[c] < len(left))) &&
	 is_tree(left, right, parent, s.left, left[c], c) && is_tree(left, right, parent, s.right, right[c], c))
}
size :: pred(s: ^Shape) -> Nat { 0 if s == nil else 1 + size(s.left) + size(s.right) }

// The first half of the original's `was_marked`: every place of the `footprint` of the shape got a mark.
all_marked :: pred(mark: []bool, s: ^Shape) -> bool { s == nil || (mark[s.place] && all_marked(mark, s.left) && all_marked(mark, s.right)) }
// The elements of the shape in order, by position, the way `fill` and `same_fringe` count them.
nth_in_order :: pred(value: []int, s: ^Shape, i: Zahl) -> int {
	0 if s == nil else
	(nth_in_order(value, s.left, i) if i < size(s.left) else
	 (value[s.place] if i == size(s.left) else nth_in_order(value, s.right, i - size(s.left) - 1)))
}
// Every place of the shape is an element of the memory the elements are in.
places_inside :: pred(value: []int, s: ^Shape) -> bool {
	s == nil || (0 <= s.place && s.place < len(value) && places_inside(value, s.left) && places_inside(value, s.right))
}
// Every frame of the walk is a shape whose places are in the memory the elements are in.
inside_the_stack :: pred(value: []int, f: ^Frames) -> bool {
	f == nil || (places_inside(value, f.shape) && inside_the_stack(value, f.next))
}

// What the in-order walk has left to give: for every frame from the top down its own element and then its right side.
skipped :: pred(f: ^Frames) -> Nat { 0 if f == nil else 1 + size(f.shape.right) + skipped(f.next) }
nth_skipped :: pred(value: []int, f: ^Frames, i: Zahl) -> int {
	0 if f == nil || i < 0 else
	(value[f.shape.place] if i == 0 else
	 (nth_in_order(value, f.shape.right, i - 1) if i <= size(f.shape.right) else nth_skipped(value, f.next, i - 1 - size(f.shape.right))))
}
// What the walk still has to give: the tree it is at and then the frames it has left open.
remaining :: pred(s: ^Shape, f: ^Frames) -> Nat { size(s) + skipped(f) }
nth_remaining :: pred(value: []int, s: ^Shape, f: ^Frames, i: Zahl) -> int {
	0 if i < 0 || remaining(s, f) <= i else
	(nth_in_order(value, s, i) if i < size(s) else nth_skipped(value, f, i - size(s)))
}

// The two steps of the in-order walk, said once so that the loops can use them: going into the left side changes the
// frames and not what is still to come, and a frame that is done is its own element and then its right side.
down_the_left :: lemma(value: []int, s: ^Shape, f: ^Frames) {
	requires s != nil
	ensures remaining(s.left, &Frames{shape = s, next = f}) == remaining(s, f)
	ensures forall i: Zahl :: 0 <= i && i < remaining(s, f) ==> nth_remaining(value, s.left, &Frames{shape = s, next = f}, i) == nth_remaining(value, s, f, i)
}
one_frame_on :: lemma(value: []int, f: ^Frames) {
	requires f != nil
	ensures forall i: Zahl :: 0 <= i && i < remaining(f.shape.right, f.next) ==> nth_skipped(value, f, i + 1) == nth_remaining(value, f.shape.right, f.next, i)
}
*/

/*
The step of the walk, the original's `bloc`: mark the node, then either go back up (a node with no sides) or rotate the
node and go on with what was its left side. `z` is the node that was left behind and `y` the one the walk is at now --
the original's `z` and `x`. Both branches leave the parent of `z` in the memory being `y`, which is the one thing the walk
is sure of about the node it left: the place it came from is the place the walk goes on with.
*/
/* @Verif
requires is_memory(left, right, parent, mark) && 0 <= x && x < len(left)
requires is_disjoint(left, right) && is_disjoint(left, parent) && is_disjoint(right, parent)
ensures z == x && mark[x] && y == parent[x] && is_memory(left, right, parent, mark)
*/
bloc :: proc(left, right, parent: []int, mark: []bool, x: int) -> (z, y: int) {
	z = x
	mark[x] = true
	if left[x] < 0 && right[x] < 0 {
		y = parent[x]
	} else {
		y = left[x]
		left[x] = right[x]
		right[x] = parent[x]
		parent[x] = y
	}
	return
}

/*
`markTree` of the original, with the rotations as its only stack: the node that the walk leaves keeps the pointer to the
place it came from, so there is nowhere else to come back to.
*/
/* @Verif
requires is_memory(left, right, parent, mark) && is_tree(left, right, parent, s, root, -1)
requires 0 <= root && root < len(left) && parent[root] < 0
requires is_disjoint(left, right) && is_disjoint(left, parent) && is_disjoint(right, parent)
ensures is_tree(left, right, parent, s, root, -1) && all_marked(mark, s)
ensures forall i in 0..<len(left) :: left[i] == old(left)[i] && right[i] == old(right)[i] && parent[i] == old(parent)[i]
ensures forall i in 0..<len(left) :: old(mark)[i] ==> mark[i]
*/
mark_tree :: proc(left, right, parent: []int, mark: []bool, s: ^Shape, root: int) {
	x := root
	z := -1
	/* @Verif
	invariant is_memory(left, right, parent, mark)
	*/
	for x >= 0 {
		z, x = bloc(left, right, parent, mark, x)
	}
}

/*
The in-order walk over the elements with an explicit stack, which is what the challenge asks for: a frame is a place whose
left side was walked and whose own element and right side are still to come, so the stack holds the ancestors of the place
the walk is at. `out` is filled from the front.
*/
/* @Verif
requires places_inside(value, s) && len(out) == size(s) && is_disjoint(out, value)
ensures forall i in 0..<len(out) :: out[i] == nth_in_order(value, s, i)
*/
in_order :: proc(value: []int, s: ^Shape, out: []int) {
	x := s
	stack: ^Frames
	n := 0
	/* @Verif
	invariant 0 <= n && n + remaining(x, stack) == len(out) && places_inside(value, x) && inside_the_stack(value, stack)
	invariant forall i in 0..<n :: out[i] == nth_in_order(value, s, i)
	invariant forall i in 0..<remaining(x, stack) :: nth_remaining(value, x, stack, i) == nth_in_order(value, s, n + i)
	decreases remaining(x, stack)
	*/
	for x != nil || stack != nil {
		/* @Verif
		invariant 0 <= n && n + remaining(x, stack) == len(out) && places_inside(value, x) && inside_the_stack(value, stack)
		invariant forall i in 0..<n :: out[i] == nth_in_order(value, s, i)
		invariant forall i in 0..<remaining(x, stack) :: nth_remaining(value, x, stack, i) == nth_in_order(value, s, n + i)
		decreases size(x)
		*/
		for x != nil {
			stack = new_clone(Frames{shape = x, next = stack})
			x = x.left
		}
		frame := stack
		stack = frame.next
		out[n] = value[frame.shape.place]
		n += 1
		x = frame.shape.right
	}
}
