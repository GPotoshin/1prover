package vacid_0_build_maze

import "core:math/rand"

/*
Building a perfect maze with a union-find structure, from the VACID-0 benchmarks, Why3 gallery entry
`vacid_0_build_maze`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_build_maze.en.html).

Why3 states the algorithm over three abstractions: `UnionFind_sig` (with a ghost `uf_pure` state and the
`repr` relation), `Graph_sig` (with an inductive `path` and the ghost refs `graph` and `num_edges`), and
`BuildMaze` itself. Only `BuildMaze` is a program; the other two are signatures whose implementations do
not exist in the gallery entry.

The port therefore makes the two structures real, since Odin has no uninterpreted `val` to leave them
as stubs:

\t- union-find is a `parent` array where every element points at one that is not bigger, so the roots
\t  are the fixpoints and following `parent` always goes down (that is also what makes `find` end). Why3
\t  keeps that array and the number of classes in one record; odin-prover can't have a slice inside a struct,
\t  so a procedure is handed `parent` and `count` and gives back the count it changed, and no struct is
\t  left at all;
\t- the graph is not stored at all. The loop invariant of the Why3 program says
\t  `same u x y <-> path g x y`, so once union-find is concrete, `path` and `same` are the same
\t  relation and the graph would carry no information the structure does not have. `edges` counts
\t  what `!num_edges` counted.

`rand` is Why3's `val rand (s:int) : int requires { 0 < s } ensures { 0 <= result < s }`; here it is
core:math/rand, whose range is the same. The Why3 procedure is marked `diverges`, and so is this one: the
walk ends with probability one, not certainly, and there is no `decreases` for that.
*/

/* @Verif
// every element points at one that is not bigger, so the roots are the fixpoints and following `parent`
// always goes down: that is what makes `find` end
below_self :: pred(parent: []int) -> bool { forall i in 0..<len(parent) :: 0 <= parent[i] && parent[i] <= i }
*/

// n singleton classes. Why3's `create` also makes the count; that is `n`, so the caller has it already, and
// a result that is a slice can't be handed back beside another one here.
/* @Verif
requires 0 <= n
ensures len(parent) == n
ensures forall i in 0..<n :: parent[i] == i
*/
create :: proc(n: int) -> (parent: []int) {
	parent = make([]int, n)
	/* @Verif
	invariant forall k in 0..<i :: parent[k] == k
	*/
	for i in 0..<n {
		parent[i] = i
	}
	return
}

// the root of x, by walking up. Why3's postcondition also says that the sizes and the classes are
// unchanged, which is why no compression happens here: compressing would change the structure.
/* @Verif
requires below_self(parent)
requires 0 <= x && x < len(parent)
decreases x
ensures 0 <= result && result <= x
ensures parent[result] == result
*/
find :: proc(parent: []int, x: int) -> (result: int) {
	if parent[x] == x {
		return x
	}
	return find(parent, parent[x])
}

// join two classes that are known to be different, by pointing the bigger root at the smaller one: that
// keeps `parent[i] <= i`, which is what makes `find` terminate. Why3's `union` returns nothing because
// its state is implicit; here the count of classes is a parameter, so the one it made comes back.
/* @Verif
requires below_self(parent)
requires 0 <= ra && ra < len(parent) && 0 <= rb && rb < len(parent)
requires ra != rb && parent[ra] == ra && parent[rb] == rb
ensures result == count - 1
ensures below_self(parent)
*/
union_classes :: proc(parent: []int, count: int, ra, rb: int) -> (result: int) {
	if ra < rb {
		parent[rb] = ra
	} else {
		parent[ra] = rb
	}
	return count - 1
}

// A number in [0, s), which is Why3's `val rand`.
/* @Verif
requires 0 < s
ensures 0 <= result && result < s
*/
rand_below :: proc(s: int) -> (result: int) {
	return rand.int_range(0, s)
}

// A random walk over the grid that joins two neighbouring cells whenever they are still in different
// classes, until only one class is left: a spanning tree of the n by n grid, which is a perfect maze.
// Why3's postcondition says `!num_edges = n * n - 1` and that the graph is a tree, which is the same
// statement as the one class the loop leaves behind; that class count is a local here, so it is the
// invariant below that carries it and only the count of edges is promised.
/* @Verif
requires 1 <= n && n < 1000
ensures edges == n * n - 1
*/
build_maze :: proc(n: int) -> (edges: int) {
	parent := create(n * n)
	count := n * n
	/* @Verif
	invariant below_self(parent)
	invariant 1 <= count && count <= n * n
	invariant count + edges == n * n
	*/
	for count > 1 {
		x := rand_below(n)
		y := rand_below(n)
		d := rand_below(2)
		w := x + 1 if d == 0 else x
		z := y if d == 0 else y + 1
		if w < n && z < n {
			a := y * n + x
			b := w * n + z
			ra := find(parent, a)
			rb := find(parent, b)
			if ra != rb {
				count = union_classes(parent, count, ra, rb)
				edges += 1
			}
		}
	}
	return
}
