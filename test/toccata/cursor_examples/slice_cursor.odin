package cursor_examples

Slice_Cursor :: struct { index: int }

/* @Verif
sum :: pred(a: []int, n: Nat) -> Zahl { 0 if n == 0 else sum(a, n - 1) + a[n - 1] }
is_inside :: pred(a: []$T, c: Slice_Cursor) -> bool { 0 <= c.index && c.index <= len(a) }
*/

// @Verif ensures result == (c.index < len(a))
is_more :: proc(a: []$T, c: Slice_Cursor) -> bool { return c.index < len(a) }

// @Verif requires is_inside(a, c^) && c.index < len(a)
// @Verif ensures is_inside(a, c^) && c.index == old(c.index) + 1 && result == a[old(c.index)]
next :: proc(a: []$T, c: ^Slice_Cursor) -> T {
	c.index += 1
	return a[c.index - 1]
}

// @Verif ensures result == int(sum(a, len(a)))
slice_sum :: proc(a: []int) -> int {
	s := 0
	c: Slice_Cursor
	// @Verif invariant is_inside(a, c) && s == int(sum(a, c.index))
	for is_more(a, c) do s += next(a, &c)
	return s
}

// @Verif ensures true
harness :: proc() {
	a := make([]int, 42)
	c: Slice_Cursor
	assert(next(a, &c) == 0)
}
