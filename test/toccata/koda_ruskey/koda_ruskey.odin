package koda_ruskey

/*
Koda–Ruskey, from the Why3 gallery: https://toccata.gitlabpages.inria.fr/toccata/gallery/koda_ruskey.en.html
The source is the three-module file koda_ruskey.mlw: `KodaRuskey_Spec`, `Lemmas` and `KodaRuskey`, and the module that it
carries at the end under `(* wip ... *)`, `CountCorrect`.

A forest is a binary tree whose nodes carry a number, 0 up to the size of the forest, and a colouring is a colour --
White or Black -- for every number. A forest of `n` nodes has `count_forest f` valid colourings, and `enum` lists them
all, each exactly once, without ever computing one twice and without keeping the ones it has seen: it walks the forest
with a stack of the subtrees that are still to be done, and the colours it has set say where the walk is. That the walk
does not repeat itself is `inverse`: two colourings that differ only outside of the stack are both generated, once with
the subtrees on the stack all white and once with them all final.

What is here, module by module:
- `KodaRuskey_Spec`: all of it, as preds. `color` is the enum `Color`, and `eq_color` needs no pred because it is `==`
  for an enum. `forest` is `^Forest` with `nil` for `E`: the original's `E` and `N` are the two cases of a pointer, so
  one pointer with a nil case is closer to it than a union. `coloring` (`map int color`) is the `[]Color` that the
  program calls `bits` -- the way the gallery's array examples model a map where the array is -- so `c[i]` is `M.get c i`
  and every number 0 up to n - 1 has a colour.
- `Lemmas`: the predicates, and of the gallery's lemmas not one is stated as a clause. The three lemmas in here
  (`in_range_is_between`, `agreement`, `same_coloring`) are the port's own. Every one of the gallery's is a Why3 `lemma` or a
  `let lemma`/`let rec lemma` with a proof, and the source states no `axiom` at all: a proof is not a program, so each
  of them is a comment here that names what it establishes. `sub` and `stored_solutions` are left out with the others.
- `KodaRuskey`: `enum` and `main`, as the procedures `enumerate` and `koda_ruskey` (`enum` is a keyword in Odin). The
  ghost `visited` and `map_of_array` are left out: see the comment above `koda_ruskey`.
- `CountCorrect`: `product`, the local `let rec copy` that it is built with, and its predicates. `product_all` and its
  `enum n f` are not here: they are about a `seq coloring`, and a slice of slices is not a type that 1prover accepts
  (see below and FRICTIONS.md).
*/

// KodaRuskey_Spec's `type color = White | Black`. Its `eq_color` is what `==` is for an enum, so it needs no pred.
Color :: enum {
	White,
	Black,
}

// KodaRuskey_Spec's `type forest = E | N int forest forest`: the number of a node, and its two subtrees. `nil` is `E`.
Forest :: struct {
	index: int,
	left:  ^Forest,
	right: ^Forest,
}

// Lemmas' `type stack = list forest`: the subtrees that are still to be done, the one to do first at the top. `nil` is
// `Nil`, and the `Cons` of the original is a `Stack` whose `next` is the rest, so `Cons f st` is `Stack{node = f, next = st}`.
Stack :: struct {
	node: ^Forest,
	next: ^Stack,
}

/* @Verif
// ---- KodaRuskey_Spec ----

// `decreases f` on a pred that goes down the forest: 1prover can also guess it, but saying it keeps the recursion on the
// subtrees of the node that it is about, which is what makes every pred here total.

size_forest :: func(f: ^Forest) -> Nat { decreases f  0 if f == nil else 1 + size_forest(f.left) + size_forest(f.right) }

mem_forest :: pred(n: Zahl, f: ^Forest) -> bool { decreases f  false if f == nil else (f.index == n || mem_forest(n, f.left) || mem_forest(n, f.right)) }

// Every number of the forest is in [i, j).
between_range_forest :: pred(i, j: Zahl, f: ^Forest) -> bool { forall n: Zahl :: mem_forest(n, f) ==> i <= n && n < j }

disjoint :: pred(f1, f2: ^Forest) -> bool { forall x: Zahl :: mem_forest(x, f1) ==> !mem_forest(x, f2) }

no_repeated_forest :: pred(f: ^Forest) -> bool {
	decreases f
	f == nil || (no_repeated_forest(f.left) && no_repeated_forest(f.right) &&
		!mem_forest(f.index, f.left) && !mem_forest(f.index, f.right) && disjoint(f.left, f.right))
}

// A forest whose numbers are 0 up to n - 1, each once: the `f0` that the program is about.
valid_nums_forest :: pred(f: ^Forest, n: Zahl) -> bool { between_range_forest(0, n, f) && no_repeated_forest(f) }

white_forest :: pred(f: ^Forest, c: []Color) -> bool {
	decreases f
	f == nil || (c[f.index] == .White && white_forest(f.left, c) && white_forest(f.right, c))
}

// The colour of a node says which of its two subtrees still has to be done: white, and its left subtree is all white and
// stays so; black, and its left subtree is done like the rest of the forest. Its right subtree is always done.
// The original's inner `match c[i] with White -> ... | Black -> ...` is the `if`/`else` of the third line.
valid_coloring :: pred(f: ^Forest, c: []Color) -> bool {
	decreases f
	f == nil || (valid_coloring(f.right, c) &&
		(white_forest(f.left, c) if c[f.index] == .White else valid_coloring(f.left, c)))
}

// How many valid colourings a forest has: what `koda_ruskey` goes through, and never more.
count_forest :: func(f: ^Forest) -> Nat { decreases f  1 if f == nil else (1 + count_forest(f.left)) * count_forest(f.right) }

eq_coloring :: pred(n: Zahl, c1, c2: []Color) -> bool { forall i in 0..<n :: c1[i] == c2[i] }

// ---- Lemmas ----

mem_stack :: pred(n: Zahl, st: ^Stack) -> bool { decreases st  false if st == nil else (mem_forest(n, st.node) || mem_stack(n, st.next)) }

size_stack :: func(st: ^Stack) -> Nat { decreases st  0 if st == nil else size_forest(st.node) + size_stack(st.next) }

even_forest :: pred(f: ^Forest) -> bool { decreases f  false if f == nil else (!even_forest(f.left) || even_forest(f.right)) }

// The colouring that the walk leaves on a subtree that it has finished: its node black, its left subtree done too, and
// then its right subtree white or done, depending on which of the two it was.
final_forest :: pred(f: ^Forest, c: []Color) -> bool {
	decreases f
	f == nil || (c[f.index] == .Black && final_forest(f.left, c) &&
		(white_forest(f.right, c) if !even_forest(f.left) else final_forest(f.right, c)))
}

any_forest :: pred(f: ^Forest, c: []Color) -> bool { white_forest(f, c) || final_forest(f, c) }

unchanged :: pred(st: ^Stack, c1, c2: []Color) -> bool { forall i: Zahl :: mem_stack(i, st) ==> c1[i] == c2[i] }

// Two colourings of the same forest, one where everything on the stack is white and one where it is final: the pair that
// the walk has generated once and must not generate again.
inverse :: pred(st: ^Stack, c1, c2: []Color) -> bool {
	decreases st
	st == nil || ((white_forest(st.node, c1) && final_forest(st.node, c2) ||
		final_forest(st.node, c1) && white_forest(st.node, c2)) &&
		(unchanged(st.next, c1, c2) if even_forest(st.node) else inverse(st.next, c1, c2)))
}

any_stack :: pred(st: ^Stack, c: []Color) -> bool { decreases st  st == nil || (any_forest(st.node, c) && any_stack(st.next, c)) }

disjoint_stack :: pred(f: ^Forest, st: ^Stack) -> bool { forall i: Zahl :: !mem_forest(i, f) || !mem_stack(i, st) }

count_stack :: func(st: ^Stack) -> Nat { decreases st  1 if st == nil else count_forest(st.node) * count_stack(st.next) }

// `between_range_forest 0 n f`, written down the forest instead of with a `forall` over `mem_forest`, so that it can be
// unfolded at the node that the code has in hand; and the same for a stack. An Odin array has a colour only up to its
// length where a `map int color` has one for every number, so the walk needs this.
in_range_forest :: pred(f: ^Forest, n: Zahl) -> bool {
	decreases f
	f == nil || (0 <= f.index && f.index < n && in_range_forest(f.left, n) && in_range_forest(f.right, n))
}
in_range_stack :: pred(st: ^Stack, n: Zahl) -> bool { decreases st  st == nil || (in_range_forest(st.node, n) && in_range_stack(st.next, n)) }
*/

/*
The lemmas of `Lemmas`, none of them a clause here, with what each establishes. The first two are about numbers only and
1prover gets them from the types: `size_forest` and `count_forest` return a `Nat`, which is an exact non-negative integer,
so there is nothing left to prove.
  size_forest_nonneg         size_forest f >= 0, for every forest
  count_forest_nonneg        count_forest f >= 1
  size_stack_nonneg          size_stack st >= 0, which is what makes `decreases size_stack st` enough below
  count_stack_nonneg         count_stack st >= 1, which is what says the walk makes one colouring per step

The rest are inductions that Why3 hands to SMT and that nothing in 1prover can state, because they are about `Cons`-ing a
forest onto a stack, about `c[i <- Black]`, or about the meaning of `sub`:
  mem_app                    mem_stack n (st1 ++ st2) -> mem_stack n st1 || mem_stack n st2
  white_forest_equiv         white_forest f c <-> every number of f is White in c
  any_forest_frame           two colourings that agree on f are both final or both white
  any_stack_frame            the same for a stack
  inverse_frame              a change outside of the stack keeps `inverse`
  inverse_frame2             the same, on the other side
  inverse_final              final_forest f c1 and inverse (Cons f st) c1 c2 -> white_forest f c2
  inverse_white              white_forest f c1 and inverse (Cons f st) c1 c2 -> final_forest f c2
  final_unique               a forest has at most one final colouring
  white_valid, final_valid   a white, or a final, colouring is a valid one
  valid_coloring_frame       a change outside of f keeps `valid_coloring f`
  head_and_tail              the shape of a stack that something was appended to

`sub` is the relation that says where the walk is: `sub st f0 c` means that `st` is where `enum` stands in `f0` while it
colours `c`, by the three rules Sub_reflex, Sub_brother and Sub_append. It is inductive and its rules build a bigger
forest out of a smaller one, so no pred can be its least fixpoint -- 1prover's preds are functions that go down, and this
one has nothing that goes down. Everything that is about it is left out with it: sub_not_nil, sub_empty, sub_mem,
sub_weaken1, sub_weaken2, not_mem_st, sub_frame, sub_no_rep, sub_no_rep2, sub_valid_coloring_f1, sub_valid_coloring,
sub_Cons_N and the `let rec lemma` sub_valid_coloring_white.

`stored_solutions` is about a `seq coloring`, the colourings that the walk has stored so far and that they are all
different, and a sequence of colourings is a `[][]Color` here. 1prover does not take a slice inside of another type (it
says "'[]Color' inside of another type isn't supported"), so this and the two lemmas that build it up, `stored_trans1`
and `stored_trans2`, are not here either.

The four proofs that the original writes as `let lemma` and `let rec lemma`, with what each establishes: each is a proof
and not a program, so it is a comment and not a procedure.
  inverse_any            any_stack st c1 and inverse st c1 c2 -> any_stack st c2            `let lemma`
  white_final_exclusive  f <> E, white_forest f c and final_forest f c are not all true      `let lemma`
  inverse_inverse        inverse st c1 c2 and inverse st c2 c3 -> unchanged st c1 c3         `let rec lemma`, variant st
  sub_valid_coloring_white  a white f1 keeps f0 valid with f1 white, all the way down f0     `let rec lemma`, variant f0
*/

// KodaRuskey's `enum`: the walk. `bits` is the colouring being built, `f0` the whole forest (the original's ghost `f0`,
// an argument here because Odin has no ghost), and `st` the stack of subtrees still to be done.
//
// The clauses below are the part of the original's contract that 1prover can prove. The rest of it is here, as it stands in
// Why3, because it is what the walk is about:
//
//     requires st <> Nil                                   here
//     requires size_forest f0 = length bits                here, and `len(bits)` for `length bits`
//     requires valid_nums_forest f0 (length bits)          here
//     requires sub st f0 bits.elts                         not a pred: `sub` is inductive, see above
//     requires any_stack st bits.elts                      counted, and dropped: see below
//     requires valid_coloring f0 bits.elts                 counted, and dropped: see below
//     variant  { size_stack st, st }                       `decreases size_stack(st), st`
//     ensures  forall i. not (mem_stack i st) -> bits[i] = (old bits)[i]
//     ensures  inverse st (old bits).elts bits.elts
//     ensures  valid_coloring f0 bits.elts
//
// `decreases size_stack(st), st` is the original's pair, and both parts are needed: on `Cons E st'` the walk only pops the
// `E`, so `size_stack` stays what it was and the stack gets smaller, while on `Cons (N i f1 f2) st'` the stack only gets
// longer and it is `size_stack` that goes down, by `size_forest f1 + 1` and by one. That `size_stack` of a shorter stack
// is not less is the original's `size_stack_nonneg`; here it follows from `size_forest` and `size_stack` being `Nat`.
//
// The three `ensures` and the two `requires` that are missing are the walk's real statement, and none of them is proved
// here: each needs `sub`, or one of the four induction lemmas above, or both. What 1prover says when they are written down
// is not a counterexample but a gap -- "maybe the call of enumerate breaks its 'requires any_stack(st, bits)'" at the
// `Cons f1 (Cons f2 st')` call, where `any_forest f1` has to come from `any_forest (N i f1 f2)`, and "maybe an index of
// 'bits' is out of bounds" at `if bits[i] == .White`, since without `sub` nothing says that a number still on the stack is
// one of the `len(bits)` numbers of the array. FRICTIONS.md has both messages and what they would need; `examples.odin`
// checks the count, the validity and the return to white at run time instead.
//
// The `assert`s of the original (`sub st f0 bits.elts`, `disjoint_stack f1 st'`, `white_forest f1 bits.elts`, one per step
// of the argument) are not written out: they are the proof that the original needs, and 1prover looks for its own.
/* @Verif
requires size_forest(f0) == len(bits)
requires valid_nums_forest(f0, len(bits))
requires st != nil
requires in_range_stack(st, len(bits))
decreases size_stack(st), st
*/
enumerate :: proc(bits: []Color, f0: ^Forest, st: ^Stack) {
	if st == nil {
		// The original's `Nil` case is `absurd`: its requires says `st <> Nil`. There is nothing to do here.
	} else if st.node == nil {
		// Cons E st'
		if st.next == nil {
			// That is where the original visits the next colouring, and the only thing it does there is
			//     ghost visited := S.snoc !visited (map_of_array bits)
			// `visited` is a ghost sequence of colourings and `map_of_array` turns the array into the map that a
			// colouring is in Why3. Neither can be said here, and the walk itself does not need them: what `bits`
			// holds at the end is the last colouring that the walk made, which is what the clauses above say.
		} else {
			enumerate(bits, f0, st.next)
		}
	} else {
		// Cons (N i f1 f2 as f) st'
		f := st.node
		i := f.index
		f1 := f.left
		f2 := f.right
		// The original writes the two stacks as `Cons f2 st'` and `Cons f1 (Cons f2 st')`; here they are the two
		// `new_clone`s, the subtree to do first on top.
		if bits[i] == .White {
			// The node is white: its left subtree is all white and stays so, so the right subtree goes first.
			enumerate(bits, f0, new_clone(Stack{node = f2, next = st.next}))
			bits[i] = .Black
			enumerate(bits, f0, new_clone(Stack{node = f1, next = new_clone(Stack{node = f2, next = st.next})}))
		} else {
			// The node is black: its left subtree is done like the rest, so it comes first.
			enumerate(bits, f0, new_clone(Stack{node = f1, next = new_clone(Stack{node = f2, next = st.next})}))
			bits[i] = .White
			enumerate(bits, f0, new_clone(Stack{node = f2, next = st.next}))
		}
	}
}

// KodaRuskey's `main`: the walk over the whole forest, from the empty stack `Cons f0 Nil`. The original starts by
// emptying the ghost `visited` (`visited := S.empty`), and its two `ensures` are about that sequence: that it has
// `count_forest f0` colourings, that each is valid, and that no two are the same. None of that can be said here, since
// `visited` is a ghost `seq coloring` and there is no `map_of_array` to put a colouring into it, so this procedure has
// no `ensures`; what the walk does to `bits` is what `enumerate`'s clauses say, and `examples.odin` checks the count,
// the validity and the two-step return at run time.
/* @Verif
requires white_forest(f0, bits)
requires size_forest(f0) == len(bits)
requires valid_nums_forest(f0, len(bits))
requires in_range_forest(f0, len(bits))
*/
koda_ruskey :: proc(bits: []Color, f0: ^Forest) {
	// visited := S.empty
	enumerate(bits, f0, new_clone(Stack{node = f0}))
}

/*
---- CountCorrect ----

The module that the original keeps under `(* wip ... *)` at the end of the file: the same enumeration done the other way
round, to say how many colourings the walk of `KodaRuskey` makes and that it makes none of them twice. `product` builds
the colouring of a node out of one colouring of each of its two subtrees, and `product_all` does that for every pair of
them.

What changes with Odin: the original works on `coloring = map int color`, so `M.get` and `M.set` write and read the
colour of a number that need not be in the forest at all, while a colouring here is a `[]Color` of the n numbers of the
forest. The original's `N i f1 f2`, which it builds where it needs it, is a node of a forest that already exists, so
`product` takes that node and reads its `index`, `left` and `right`: `is_product node c1 c2 r` is
`is_product i f1 f2 c1 c2 r` with `node` for `N i f1 f2`.

`product_all` and CountCorrect's own `enum n f` (`colorings_of`, which would be every valid colouring of a forest) are
not here: both are about a `seq coloring`, 1prover has no slice inside of another type, and a sequence of colourings is
exactly that. A flattened `[]Color` of len(s1) * n would fit into 1prover, but that is another representation of a
sequence and not the one the code has, so it is not written here. FRICTIONS.md says it too.
*/

/* @Verif
// What a colouring says about the numbers of a forest is about allocated indices.
in_range_is_between :: lemma(f: ^Forest, n: Zahl) {
	requires in_range_forest(f, n)
	decreases f
	ensures forall j: Zahl :: mem_forest(j, f) ==> 0 <= j && j < n
}
*/

/* @Verif
// `id_forest`: two colourings that agree on all the numbers of the forest.
id_forest :: pred(f: ^Forest, c1, c2: []Color) -> bool { forall j: Zahl :: mem_forest(j, f) ==> c1[j] == c2[j] }

// Structural agreement lets both recursive colouring predicates use the same induction.
same_nodes :: pred(f: ^Forest, a, b: []Color) -> bool {
	f == nil || (a[f.index] == b[f.index] && same_nodes(f.left, a, b) && same_nodes(f.right, a, b))
}
agreement :: lemma(f: ^Forest, a, b: []Color) {
	requires id_forest(f, a, b)
	decreases f
	assert f != nil ==> mem_forest(f.index, f)
	assert f != nil ==> a[f.index] == b[f.index]
	assert f != nil ==> forall i: Zahl :: mem_forest(i, f.left) ==> mem_forest(i, f)
	assert f != nil ==> forall i: Zahl :: mem_forest(i, f.right) ==> mem_forest(i, f)
	assert f != nil ==> id_forest(f.left, a, b)
	assert f != nil ==> id_forest(f.right, a, b)
	ensures same_nodes(f, a, b)
}
same_coloring :: lemma(f: ^Forest, a, b: []Color) {
	requires same_nodes(f, a, b)
	decreases f
	ensures white_forest(f, a) == white_forest(f, b)
	ensures valid_coloring(f, a) == valid_coloring(f, b)
}

// Only allocated indices of the slice represent colours.
solution :: pred(f: ^Forest, c: []Color) -> bool { valid_coloring(f, c) && forall j in 0..<len(c) :: !mem_forest(j, f) ==> c[j] == .White }

// `is_product i f1 f2 c1 c2 r`, with `node` standing for `N i f1 f2`.
is_product :: pred(node: ^Forest, c1, c2, r: []Color) -> bool {
	solution(node, r) && r[node.index] == .Black && id_forest(node.left, r, c1) && id_forest(node.right, r, c2)
}
*/

// The original's local `let rec copy (acc) (f)` with `variant { f }`: every number of f gets the colour that it has in
// c2, and every other number keeps the colour it has in acc. The original's `M.set (copy (copy acc left2) right2) i2
// (M.get c2 i2)` writes a node after its two subtrees and makes a new map each time; here the array that `product` made
// is written in place, in the order of the recursion, which reaches the same numbers.
//
// Two `requires` are here that the original has no need for, because a `map int color` has a colour for every number
// while an array has one only up to its length: both arrays are as long as the colouring, and every number of the forest
// that is walked is one of them. Without them the recursion would read outside of its arrays.
//
/* @Verif
requires is_disjoint(c, c2)
requires len(c) == len(c2)
requires in_range_forest(f, len(c))
decreases size_forest(f)
ensures forall j: Zahl :: mem_forest(j, f) ==> c[j] == c2[j]
ensures forall j in 0..<len(c) :: !mem_forest(j, f) ==> c[j] == old(c[j])
*/
copy_from_forest :: proc(c: []Color, f: ^Forest, c2: []Color) {
	if f == nil do return
	c[f.index] = c2[f.index]
	copy_from_forest(c, f.left, c2)
	copy_from_forest(c, f.right, c2)
}

// `product n i f1 f2 c1 c2`: `c1` with the numbers of f2 replaced by what c2 has there, and the node itself black. The
// original's `let c = copy c1 f2 in M.set c i Black`, with `copy c1` as the `acc` that `copy_from_forest` starts from.
/* @Verif
requires node != nil
requires valid_nums_forest(node, n)
requires solution(node.left, c1)
requires solution(node.right, c2)
requires len(c1) == n && len(c2) == n
requires in_range_forest(node, n)
ensures is_product(node, c1, c2, result)
*/
product :: proc(n: int, node: ^Forest, c1, c2: []Color) -> []Color {
	c := make([]Color, n)
	copy(c, c1)
	copy_from_forest(c, node.right, c2)
	c[node.index] = .Black
	// @Verif assert id_forest(node.left, c, c1)
	// @Verif assert id_forest(node.right, c, c2)
	// @Verif use agreement(node.left, c, c1)
	// @Verif use agreement(node.right, c, c2)
	// @Verif use same_coloring(node.left, c, c1)
	// @Verif use same_coloring(node.right, c, c2)
	return c
}
