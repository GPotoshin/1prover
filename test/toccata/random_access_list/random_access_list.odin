package random_access_list

/*
Random access lists, from the Why3 gallery entry "random_access_list" (examples/random_access_list.mlw):
https://toccata.gitlabpages.inria.fr/toccata/gallery/random_access_list.en.html

A list that is indexed in binary. Why3's type changes its own parameter as it goes down:

	ral 'a = Empty | Zero (ral ('a, 'a)) | One 'a (ral ('a, 'a))

so a Zero or a One pushes one level down and holds values of twice the width there. A list of n values is about log2 n
levels deep, and looking a value up takes as many steps as n has binary digits.

Odin has no type that changes its own parameter, so the level is carried by the values and by the nodes instead:

  - a level's tuple is a Block, a complete binary tree whose leaves are the values, so a level-k value is a block of
    2^k values and `pair` is Why3's (x, y);
  - a node says its own `level`, which is what the type parameter of `ral 'a` says; a block at level k holds 2^k values,
    and that is the `shaped` of the clauses below. It is computed from the rest of the list, which is one level deeper,
    and from the block itself at the bottom.

Almost nothing of this is proved: see FRICTIONS.md.
*/

Kind :: enum {
	Zero, // nothing in front: the rest holds pairs, so what it holds is twice as wide
	One, // a block of this level in front of the same
}

// What one level holds, as a complete binary tree: a leaf is one value, a node is its two halves in order.
Block :: struct($T: typeid) {
	value: T,
	left:  ^Block(T),
	right: ^Block(T),
}

// A random access list. nil is Empty; the rest of a node is the list one level down, and the kind says whether a block
// of this level is in front. `level` is what the type of Why3's three cases says, and Odin has no type that says it.
Node :: struct($T: typeid) {
	level: int,
	kind:  Kind,
	block: ^Block(T),
	rest:  ^Node(T),
}

/* @Verif
// The leaves of one block, from left to right, and then the rest: Why3's `flatten` for one pair, all the way down.
flattened :: pred(b: ^Block($T), rest: ^List_Of(T)) -> ^List_Of(T) {
	rest if b == nil else (flattened(b.left, flattened(b.right, rest)) if b.left != nil else {b.value, ..rest})
}

// How many leaves a block has, and how many pairs are stacked in it (a leaf is a level-0 block).
block_length :: pred(b: ^Block($T)) -> Nat {
	0 if b == nil else (1 if b.left == nil && b.right == nil else block_length(b.left) + block_length(b.right))
}
block_depth :: pred(b: ^Block($T)) -> Nat { 0 if b == nil else (1 + block_depth(b.left) if b.left != nil else 0) }

// A pair joins blocks at the same level. Counting leaves alone would admit skew trees.
complete :: pred(b: ^Block($T)) -> bool {
	b == nil || (b.left == nil && b.right == nil) ||
		(b.left != nil && b.right != nil && complete(b.left) && complete(b.right) &&
		 block_depth(b.left) == block_depth(b.right))
}

flattened_length :: lemma(b: ^Block($T), rest: ^List_Of(T)) {
	requires complete(b)
	ensures len(flattened(b, rest)) == block_length(b) + len(rest)
	decreases b
}

// 2 to the power of a level: how many values a block at that level holds.
two :: pred(level: Zahl) -> Nat { 1 if level <= 0 else 2 * two(level - 1) }

// The level of a node, and 0 for the empty list.
lev :: pred(t: ^Node($T)) -> Zahl { 0 if t == nil else t.level }

// Why3's `elements`: what the list holds, from the left, all the way down to the leaves. At level 0, where every value
// is one leaf, these are the values themselves; one level down they are pairs of them, so every value here is 2^level
// of them one after the other.
content :: pred(t: ^Node($T)) -> ^List_Of(T) {
	nil if t == nil else (content(t.rest) if t.kind == .Zero else flattened(t.block, content(t.rest)))
}

// What `size` computes, as an exact number: a Zero doubles what is under it, a One puts one value in front.
sized :: pred(t: ^Node($T)) -> Nat { 0 if t == nil else (2 * sized(t.rest) if t.kind == .Zero else 1 + 2 * sized(t.rest)) }

// How many levels there are under this node, for the variants of the recursions.
depth :: pred(t: ^Node($T)) -> Nat { 0 if t == nil else 1 + depth(t.rest) }

// The shape that Why3's three cases have by their type: a One has a complete block of exactly 2^level values, a Zero
// holds nothing of its own, and the rest is the same one level deeper.
shaped :: pred(t: ^Node($T)) -> bool {
	t == nil || 0 <= t.level && shaped(t.rest) && (t.rest == nil || t.rest.level == t.level + 1) &&
		((t.block != nil && complete(t.block) && block_depth(t.block) == t.level && block_length(t.block) == two(t.level)) if t.kind == .One else t.block == nil)
}

// The values with the one at `i` replaced, and the same for a run of `values` put in the place of what starts at `at`.
// `replaced_values` is `set (elements l) i v` for the list at level 0.
replaced_values :: pred(s: ^List_Of(T), i: Zahl, value: T) -> ^List_Of(T) {
	nil if s == nil else ({value, ..s.rest} if i <= 0 else {s.first, ..replaced_values(s.rest, i - 1, value)})
}
put_all :: pred(s: ^List_Of(T), at: Zahl, values: ^List_Of(T)) -> ^List_Of(T) {
	nil if s == nil else (list_joined(values, list_rest(s, len(values))) if at <= 0 else {s.first, ..put_all(s.rest, at - 1, values)})
}
*/

// THE THREE CASES

// @Verif ensures result != nil && complete(result) && block_length(result) == 1 && block_depth(result) == 0 && flattened(result, nil) == {value}
leaf :: proc(value: $T) -> ^Block(T) {
	return new_clone(Block(T){value = value})
}

/* @Verif
requires left != nil && right != nil && complete(left) && complete(right)
requires block_depth(left) == block_depth(right)
ensures result != nil && complete(result) && result.left == left && result.right == right
ensures flattened(result, nil) == flattened(left, flattened(right, nil))
ensures block_length(result) == block_length(left) + block_length(right)
ensures block_depth(result) == 1 + block_depth(left)
*/
pair :: proc(left: ^Block($T), right: ^Block(T)) -> ^Block(T) {
	return new_clone(Block(T){left = left, right = right})
}

// @Verif ensures result == block_depth(b)
depth_of_block :: proc(b: ^Block($T)) -> int {
	if b == nil do return 0
	return 1 + depth_of_block(b.left) if b.left != nil else 0
}

/* @Verif
requires rest == nil || 0 < rest.level
ensures result != nil && result.kind == .Zero && result.block == nil && result.rest == rest
ensures lev(result) == (lev(rest) - 1 if rest != nil else 0) && shaped(result) == shaped(rest)
*/
zero :: proc(rest: ^Node($T)) -> ^Node(T) {
	return new_clone(Node(T){level = rest.level - 1 if rest != nil else 0, kind = .Zero, rest = rest})
}

/* @Verif
requires rest == nil || 0 < rest.level
ensures result != nil && result.kind == .One && result.block == block && result.rest == rest
ensures lev(result) == (lev(rest) - 1 if rest != nil else block_depth(block))
ensures shaped(result) == (block != nil && complete(block) && block_depth(block) == lev(result) && block_length(block) == two(lev(result)) && shaped(rest))
*/
one :: proc(block: ^Block($T), rest: ^Node(T)) -> ^Node(T) {
	level := depth_of_block(block)
	if rest != nil do level = rest.level - 1
	return new_clone(Node(T){level = level, kind = .One, block = block, rest = rest})
}

// THE FOUR OPERATIONS OF THE SOURCE

/* @Verif
requires shaped(l) && sized(l) * two(lev(l)) <= max(int)
decreases depth(l)
ensures result == sized(l)
ensures len(content(l)) == result * two(lev(l))
*/
size :: proc(l: ^Node($T)) -> int {
	if l == nil do return 0
	if l.kind == .Zero do return 2 * size(l.rest)
	// @Verif use flattened_length(l.block, content(l.rest))
	return 1 + 2 * size(l.rest)
}

/* @Verif
requires block != nil && complete(block) && shaped(l)
requires l == nil || block_depth(block) == lev(l)
requires block_length(block) == two(block_depth(block))
decreases depth(l)
ensures content(result) == flattened(block, content(l))
ensures sized(result) == sized(l) + 1 && lev(result) == block_depth(block)
ensures shaped(result)
*/
push :: proc(block: ^Block($T), l: ^Node(T)) -> ^Node(T) {
	if l == nil do return one(block, l)
	if l.kind == .Zero do return one(block, l.rest)
	return zero(push(pair(block, l.block), l.rest))
}

/* @Verif
requires shaped(l) && lev(l) == 0
ensures content(result) == {value, ..content(l)}
ensures sized(result) == sized(l) + 1 && lev(result) == 0
ensures shaped(result)
*/
cons :: proc(value: $T, l: ^Node(T)) -> ^Node(T) {
	return push(leaf(value), l)
}

/* @Verif
requires shaped(l) && 0 <= i && i < sized(l)
decreases i, depth(l)
ensures result != nil && block_depth(result) == lev(l)
ensures lev(l) == 0 ==> result.value == list_element(content(l), i)
ensures forall k in 0..<two(lev(l)) :: list_element(flattened(result, nil), k) == list_element(content(l), i * two(lev(l)) + k)
ensures complete(result) && block_length(result) == two(lev(l))
*/
lookup :: proc(i: int, l: ^Node($T)) -> ^Block(T) {
	if l == nil do return nil
	if l.kind == .One {
		if i == 0 do return l.block
		return lookup(i - 1, zero(l.rest))
	}
	both := lookup(i / 2, l.rest)
	return both.left if i % 2 == 0 else both.right
}

// The four operations at the bottom level, where a value is what a reader of the list sees.
/* @Verif
requires shaped(l) && lev(l) == 0 && 0 <= i && i < len(content(l))
ensures result == list_element(content(l), i)
*/
value_at :: proc(i: int, l: ^Node($T)) -> T {
	return lookup(i, l).value
}

/* @Verif
requires shaped(l) && content(l) != nil
decreases depth(l)
ensures content(result) == list_rest(content(l), two(lev(l)))
ensures shaped(result)
*/
tail :: proc(l: ^Node($T)) -> ^Node(T) {
	if l == nil do return nil
	if l.kind == .One do return zero(l.rest)
	first := lookup(0, l.rest)
	return one(first.right, tail(l.rest))
}

/* @Verif
requires shaped(l) && y != nil && complete(y) && block_depth(y) == lev(l) && block_length(y) == two(lev(l)) && 0 <= i && i < sized(l)
decreases i, depth(l)
ensures content(result) == put_all(content(l), i * two(lev(l)), flattened(y, nil))
ensures result != nil && result.kind == l.kind && lev(result) == lev(l)
ensures shaped(result)
*/
update :: proc(i: int, y: ^Block($T), l: ^Node(T)) -> ^Node(T) {
	if l == nil do return nil
	if l.kind == .One {
		if i == 0 do return one(y, l.rest)
		return one(l.block, update(i - 1, y, zero(l.rest)).rest)
	}
	both := lookup(i / 2, l.rest)
	next := pair(y, both.right) if i % 2 == 0 else pair(both.left, y)
	return zero(update(i / 2, next, l.rest))
}

// The update with a value instead of a block, which is what the callers of the first module write: Why3's third module
// reaches it as `fupdate (fun _ -> y)`, and Odin has no closure to write that with, so the value goes to its block.
/* @Verif
requires shaped(l) && lev(l) == 0 && 0 <= i && i < len(content(l))
ensures content(result) == replaced_values(content(l), i, value)
ensures shaped(result)
*/
update_value :: proc(i: int, value: $T, l: ^Node(T)) -> ^Node(T) {
	return update(i, leaf(value), l)
}

// UPDATING WITH A PROCEDURE (module RandomAccessListWithSeq)

// @Verif requires complete(b) && block_length(b) <= max(int)
// @Verif decreases b
// @Verif ensures result == block_length(b)
leaves :: proc(b: ^Block($T)) -> int {
	if b == nil do return 0
	if b.left == nil && b.right == nil do return 1
	return leaves(b.left) + leaves(b.right)
}

// The block with the procedure applied to the value at `at`. Why3 gets here through the functions `aux i f` that it
// builds on the way down; here the number `at` says where in the block the value sits, so no function is built.
/* @Verif
requires complete(b) && block_length(b) <= max(int) && 0 <= at && at < block_length(b)
decreases b
ensures block_depth(result) == block_depth(b)
ensures result != nil && complete(result) && block_length(result) == block_length(b)
*/
change_at :: proc(f: proc(x: $T) -> T, at: int, b: ^Block(T)) -> ^Block(T) {
	if b == nil do return nil
	if b.left == nil && b.right == nil do return leaf(f(b.value))
	half := leaves(b.left)
	if at < half do return pair(change_at(f, at, b.left), b.right)
	return pair(b.left, change_at(f, at - half, b.right))
}

// The walk to the value at `i`. Why3 carries a new function `aux i f` down at every level; here the same information is
// two numbers: where in the block the value sits, and how wide the halves of that block are.
/* @Verif
requires shaped(l) && 0 <= i && i < sized(l)
requires scale == two(lev(l)) && 0 <= at && at < scale && scale * sized(l) <= max(int)
decreases i, depth(l)
ensures shaped(result) && lev(result) == lev(l) && sized(result) == sized(l)
ensures result != nil
*/
going_down :: proc(f: proc(x: $T) -> T, i: int, at: int, scale: int, l: ^Node(T)) -> ^Node(T) {
	if l == nil do return nil
	if l.kind == .One {
		if i == 0 do return one(change_at(f, at, l.block), l.rest)
		return push(l.block, going_down(f, i - 1, at, scale, zero(l.rest)))
	}
	return zero(going_down(f, i / 2, at + (i % 2) * scale, 2 * scale, l.rest))
}

/* @Verif
requires shaped(l) && lev(l) == 0 && 0 <= i && i < len(content(l)) && len(content(l)) <= max(int)
ensures len(content(result)) == len(content(l)) && shaped(result)
ensures forall j: Zahl :: 0 <= j && j < len(content(l)) && j != i ==> content(result)[j] == content(l)[j]
*/
fupdate :: proc(f: proc(x: $T) -> T, i: int, l: ^Node(T)) -> ^Node(T) {
	return going_down(f, i, 0, 1, l)
}
