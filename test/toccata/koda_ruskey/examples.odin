package koda_ruskey

import "core:fmt"

// odin run test/toccata/koda_ruskey

// nil is `E`, and `node(i, left, right)` is `N i f1 f2`.
node :: proc(i: int, left, right: ^Forest) -> ^Forest {
	return new_clone(Forest{index = i, left = left, right = right})
}

// ---- KodaRuskey_Spec as plain Odin, for the asserts below ----

// `size_forest`, `count_forest`, `white_forest`, `even_forest`, `final_forest` and `valid_coloring`, written out again:
// in the port they are preds, which are clauses and not procedures, so there is nothing to call on a forest at run time.
size_now :: proc(f: ^Forest) -> int {
	return 0 if f == nil else 1 + size_now(f.left) + size_now(f.right)
}

count_now :: proc(f: ^Forest) -> int {
	return 1 if f == nil else (1 + count_now(f.left)) * count_now(f.right)
}

all_white_now :: proc(f: ^Forest, c: []Color) -> bool {
	return true if f == nil else (c[f.index] == .White && all_white_now(f.left, c) && all_white_now(f.right, c))
}

even_now :: proc(f: ^Forest) -> bool {
	return false if f == nil else (!even_now(f.left) || even_now(f.right))
}

final_now :: proc(f: ^Forest, c: []Color) -> bool {
	if f == nil do return true
	if c[f.index] != .Black do return false
	if !final_now(f.left, c) do return false
	return all_white_now(f.right, c) if !even_now(f.left) else final_now(f.right, c)
}

valid_now :: proc(f: ^Forest, c: []Color) -> bool {
	if f == nil do return true
	if c[f.index] == .White {
		if !all_white_now(f.left, c) do return false
	} else if !valid_now(f.left, c) {
		return false
	}
	return valid_now(f.right, c)
}

paint_white :: proc(f: ^Forest, c: []Color) {
	if f == nil do return
	c[f.index] = .White
	paint_white(f.left, c)
	paint_white(f.right, c)
}

slice_equal :: proc(a, b: []Color) -> bool {
	if len(a) != len(b) do return false
	for i in 0 ..< len(a) do if a[i] != b[i] do return false
	return true
}

// A colouring as a number, one bit per colour. The examples keep the ones that they have seen in a `[64]int` and not in a
// slice of slices: a slice inside of another type is the one thing that this port cannot use, see koda_ruskey.odin.
mask_of :: proc(c: []Color) -> int {
	m := 0
	for x, i in c do if x == .Black do m |= 1 << uint(i)
	return m
}

// Every colouring of the numbers of the forest, one after the other, and how many of them are valid. That this is
// `count_forest f` is the statement that the walk of the program goes through all of them, and it is what `koda_ruskey`
// is about; the walk itself never computes a colouring twice, so the two numbers have to be the same one.
count_valid_by_hand :: proc(f: ^Forest) -> int {
	n := size_now(f)
	c := make([]Color, n)
	defer delete(c)
	valid := 0
	for mask in 0 ..< (1 << uint(n)) {
		for i in 0 ..< n do c[i] = .Black if (mask & (1 << uint(i))) != 0 else .White
		if valid_now(f, c) do valid += 1
	}
	return valid
}

// ---- the walk ----

// One pass of `enum` over the whole forest, from the empty stack `Cons f0 Nil`: `bits` comes out as the walk leaves it.
walk :: proc(bits: []Color, f: ^Forest) {
	enumerate(bits, f, new_clone(Stack{node = f}))
}

// What one pass of `enum` does to a forest, with the stack `Cons f0 Nil` that `main` gives it. It starts from a colouring
// that is all white on the forest, which is the `requires` of `main`, and `inverse` with that one-element stack says
// what comes out: white on the forest before means final on it after, and final before means white after. So the passes
// go white, final, white, final, and a colouring that is neither of the two is never seen. `final_forest` of a valid
// forest is the one colouring with every number black, and the count of it is the number that `count_forest` gives.
check_walk :: proc(name: string, f: ^Forest) {
	n := size_now(f)
	white := make([]Color, n)
	defer delete(white)
	paint_white(f, white)
	current := make([]Color, n)
	defer delete(current)
	copy(current, white)

	assert(all_white_now(f, current) && valid_now(f, current))
	fmt.printf("\t%s:", name)
	fmt.print(" ", current)

	walk(current, f) // a white colouring goes to the final one
	fmt.print(" -> ", current)
	assert(final_now(f, current) && valid_now(f, current))
	assert(mask_of(current) == (1 << uint(n)) - 1) // every number black

	walk(current, f) // and a final one goes back to white
	fmt.print(" -> ", current)
	assert(slice_equal(current, white))

	walk(current, f) // and a white one to the same final one again
	fmt.print(" -> ", current)
	assert(final_now(f, current) && valid_now(f, current))
	fmt.println()
}

// `product` of CountCorrect, on a node whose two subtrees have one colouring each: the result is `c1` with the numbers of
// the right subtree taken from `c2`, and the node itself black, and it is a valid colouring of the whole node.
check_product :: proc(node_: ^Forest, c1, c2, expected: []Color) {
	r := product(size_now(node_), node_, c1, c2)
	defer delete(r)
	fmt.print("\tproduct(", c1, ", ", c2, ") = ", r)
	if valid_now(node_, r) do fmt.print(" (valid)")
	fmt.println()
	assert(slice_equal(r, expected))
	assert(valid_now(node_, r))
}

main :: proc() {
	// 1. one node: two valid colourings, and the walk goes from the white one to the final one.
	one := node(0, nil, nil)
	check_walk("one node", one)
	assert(size_now(one) == 1 && count_now(one) == 2)
	assert(count_valid_by_hand(one) == count_now(one))

	// 2. a root with two children, numbers 0, 1 and 2: six valid colourings.
	tree := node(0, node(1, nil, nil), node(2, nil, nil))
	check_walk("root and two children", tree)
	assert(size_now(tree) == 3 && count_now(tree) == 6)
	assert(count_valid_by_hand(tree) == count_now(tree))

	// 3. a chain of three nodes down the left: four valid colourings.
	chain := node(0, node(1, node(2, nil, nil), nil), nil)
	check_walk("three down the left", chain)
	assert(size_now(chain) == 3 && count_now(chain) == 4)
	assert(count_valid_by_hand(chain) == count_now(chain))

	// CountCorrect: one colouring of each subtree of `tree` -- the second node black with the rest white on the left,
	// the third black with the rest white on the right -- and their product, which is the whole forest black.
	c1 := []Color{.White, .Black, .White}
	c2 := []Color{.White, .White, .Black}
	check_product(tree, c1, c2, []Color{.Black, .Black, .Black})
	assert(slice_equal(c1, []Color{.White, .Black, .White})) // `product` wrote into its own array and not into c1
	assert(slice_equal(c2, []Color{.White, .White, .Black}))

	fmt.println("koda_ruskey: all assertions hold")
}
