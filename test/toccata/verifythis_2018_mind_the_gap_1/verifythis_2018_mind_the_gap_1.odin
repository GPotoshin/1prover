package verifythis_2018_mind_the_gap_1

// VerifyThis 2018: "mind the gap", first solution (Why3 gallery, examples/verifythis_2018_mind_the_gap_1.mlw).
// A gap buffer: an array with a hole data[l..r) in it, and the content is what is outside the hole, so moving the
// cursor is copying one character into the hole. Why3 keeps the content as a ghost sequence in the record; odin-prover
// can't have a slice in a struct, so the content is the predicate contents_at, and the record keeps only l, r and the
// growth constant K.

/* @Verif
// The gap-buffer invariant of the original: the hole is inside the array.
gap_ok :: pred(data: []u8, g: Gap) -> bool { 0 <= g.l && g.l <= g.r && g.r <= len(data) }

// How many characters the buffer holds.
len_contents :: pred(data: []u8, g: Gap) -> int { len(data) - g.r + g.l }

// Character i of the content: in front of the hole, or behind it.
contents_at :: pred(data: []u8, g: Gap, i: Zahl) -> u8 { data[i] if i < g.l else data[i + g.r - g.l] }

// Throwing away a hole of another size: the characters do not change.
same_contents :: pred(after: []u8, b: Gap, before: []u8, a: Gap) -> bool {
	len_contents(after, b) == len_contents(before, a) &&
	forall i in 0..<len_contents(before, a) :: contents_at(after, b, i) == contents_at(before, a, i)
}
*/

Gap :: struct {
	l:      int,
	r:      int,
	growth: int, // K of the problem statement
}

// @Verif requires g != nil && gap_ok(data, g^)
// @Verif ensures gap_ok(data, g^) && g.l == (old(g.l) - 1 if old(g.l) != 0 else old(g.l))
// @Verif ensures same_contents(data, g^, old(data), old(g^))
left :: proc(data: []u8, g: ^Gap) {
	if g.l != 0 {
		g.l -= 1
		g.r -= 1
		data[g.r] = data[g.l]
	}
}

// @Verif requires g != nil && gap_ok(data, g^)
// @Verif ensures gap_ok(data, g^) && g.l == (old(g.l) + 1 if old(g.r) != len(data) else old(g.l))
// @Verif ensures same_contents(data, g^, old(data), old(g^))
right :: proc(data: []u8, g: ^Gap) {
	if g.r != len(data) {
		data[g.l] = data[g.r]
		g.l += 1
		g.r += 1
	}
}

// @Verif requires g != nil && gap_ok(data, g^)
// @Verif ensures gap_ok(data, g^) && g.l == (old(g.l) - 1 if old(g.l) != 0 else old(g.l))
// @Verif ensures len_contents(data, g^) == (old(len_contents(data, g^)) - 1 if old(g.l) != 0 else old(len_contents(data, g^)))
delete_char :: proc(data: []u8, g: ^Gap) {
	if g.l != 0 {
		g.l -= 1
	}
}

// The capacity increment: a constant in the problem statement, kept here so that the example can choose one.
// @Verif requires g != nil && 0 < g.growth
// @Verif ensures result == g.growth && result > 0
growth :: proc(g: ^Gap) -> (result: int) {
	return g.growth
}

// @Verif requires g != nil && gap_ok(data, g^) && 0 < g.growth
// @Verif requires g.growth <= max(int) - len(data)
// @Verif ensures gap_ok(result, g^) && g.l == old(g.l) && g.l < g.r
// @Verif ensures same_contents(result, g^, old(data), old(g^))
grow :: proc(data: []u8, g: ^Gap) -> (result: []u8) {
	k := growth(g)
	result = make([]u8, len(data) + k)
	copy(result[0:g.l], data[0:g.l])
	copy(result[g.r + k:], data[g.r:])
	g.r += k
	return
}

// Why3's insert is `if b.l = b.r then grow (); b.data[b.l] <- x; b.l <- b.l + 1`, which needs the array of the record to
// change inside the operation. Odin's grow gives back a new array, so the port has the two halves of it: insert writes at
// the cursor when there is room in the hole, and insert_growing makes room with grow first.
// @Verif requires g != nil && gap_ok(data, g^) && g.l < g.r
// @Verif ensures gap_ok(data, g^) && g.l == old(g.l) + 1 && g.r == old(g.r)
// @Verif ensures len_contents(data, g^) == old(len_contents(data, g^)) + 1
// @Verif ensures contents_at(data, g^, old(g.l)) == x
// @Verif ensures forall i in 0..<old(g.l) :: contents_at(data, g^, i) == contents_at(old(data), old(g^), i)
// @Verif ensures forall i in old(g.l) + 1..<len_contents(data, g^) :: contents_at(data, g^, i) == contents_at(old(data), old(g^), i - 1)
insert :: proc(data: []u8, g: ^Gap, x: u8) {
	data[g.l] = x
	g.l += 1
}

// @Verif requires g != nil && gap_ok(data, g^) && 0 < g.growth
// @Verif requires g.growth <= max(int) - len(data)
// @Verif ensures gap_ok(result, g^) && g.l < g.r
// @Verif ensures len_contents(result, g^) == old(len_contents(data, old(g^)))
insert_growing :: proc(data: []u8, g: ^Gap) -> (result: []u8) {
	result = grow(data, g)
	return
}
