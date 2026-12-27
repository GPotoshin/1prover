package verifythis_2018_mind_the_gap_2

// VerifyThis 2018: "mind the gap", second solution (Why3 gallery, examples/verifythis_2018_mind_the_gap_2.mlw).
// Why3 has a record `buffer { mutable data; mutable l; mutable r }` and a global `val b: buffer`. odin-prover can't have a
// slice in a struct, so the array is a parameter and the record keeps l and r; the content is not stored at all, it is
// `contents b i`, exactly as in the original: the elements in front of the hole, then the ones behind it.

/* @Verif
// The invariant of the type buffer.
buffer_ok :: pred(data: []u8, l: int, r: int) -> bool { 0 <= l && l <= r && r <= len(data) }

// How many characters the buffer holds: data.length - r + l.
len_contents :: pred(data: []u8, l: int, r: int) -> int { len(data) - r + l }

// The cursor, which is l.
cursor_pos :: pred(l: int) -> int { l }

// Character i of the content: in front of the hole, or behind it.
contents :: pred(data: []u8, l: int, r: int, i: Zahl) -> u8 { data[i] if i < l else data[i + r - l] }

// Moving the cursor does not change the content.
same_contents :: pred(after: []u8, la: int, ra: int, before: []u8, lb: int, rb: int) -> bool {
	len_contents(after, la, ra) == len_contents(before, lb, rb) &&
	forall i in 0..<len_contents(before, lb, rb) :: contents(after, la, ra, i) == contents(before, lb, rb, i)
}

// What insert does to the content: one character more, x at the cursor, the rest shifted.
contents_inserted :: pred(after: []u8, la: int, ra: int, before: []u8, lb: int, rb: int, x: u8, pos: Zahl) -> bool {
	len_contents(after, la, ra) == len_contents(before, lb, rb) + 1 &&
	0 <= pos && pos <= len_contents(before, lb, rb) &&
	(forall i in 0..<pos :: contents(after, la, ra, i) == contents(before, lb, rb, i)) &&
	contents(after, la, ra, pos) == x &&
	(forall i in pos + 1..<len_contents(after, la, ra) :: contents(after, la, ra, i) == contents(before, lb, rb, i - 1))
}

// What delete does to the content: the character at pos is gone and the rest closes up.
contents_deleted :: pred(after: []u8, la: int, ra: int, before: []u8, lb: int, rb: int, pos: Zahl) -> bool {
	len_contents(after, la, ra) == len_contents(before, lb, rb) - 1 &&
	0 <= pos && pos < len_contents(before, lb, rb) &&
	(forall i in 0..<pos :: contents(after, la, ra, i) == contents(before, lb, rb, i)) &&
	(forall i in pos..<len_contents(after, la, ra) :: contents(after, la, ra, i) == contents(before, lb, rb, i + 1))
}

// k = 42, the capacity increment of the original: `let constant k = 42`. A pred with no arguments can't be called
// from a clause, so the number is written out where the original writes k.
*/

// k of the original, `let constant k = 42`.
K :: 42

Buffer :: struct {
	l: int,
	r: int,
}

// @Verif requires buffer_ok(data, b.l, b.r) && b.l > 0
// @Verif ensures buffer_ok(data, b.l, b.r) && cursor_pos(b.l) == old(cursor_pos(b.l)) - 1
// @Verif ensures same_contents(data, b.l, b.r, old(data), old(b.l), old(b.r))
left :: proc(data: []u8, b: ^Buffer) {
	if b.l != 0 {
		b.l -= 1
		b.r -= 1
		data[b.r] = data[b.l]
	}
}

// @Verif requires buffer_ok(data, b.l, b.r) && b.r < len(data)
// @Verif ensures buffer_ok(data, b.l, b.r) && cursor_pos(b.l) == old(cursor_pos(b.l)) + 1
// @Verif ensures same_contents(data, b.l, b.r, old(data), old(b.l), old(b.r))
right :: proc(data: []u8, b: ^Buffer) {
	if b.r != len(data) {
		data[b.l] = data[b.r]
		b.l += 1
		b.r += 1
	}
}

// @Verif requires buffer_ok(data, b.l, b.r)
// @Verif ensures buffer_ok(result, b.l, b.r) && b.l == old(b.l) && b.r == old(b.r) + K
// @Verif ensures same_contents(result, b.l, b.r, old(data), old(b.l), old(b.r))
grow :: proc(data: []u8, b: ^Buffer) -> (result: []u8) {
	kk := K
	result = make([]u8, len(data) + kk)
	copy(result[0:b.l], data[0:b.l])
	copy(result[b.r + kk:], data[b.r:])
	b.r += kk
	return
}

// @Verif requires buffer_ok(data, b.l, b.r) && b.l < b.r
// @Verif ensures buffer_ok(data, b.l, b.r) && cursor_pos(b.l) == old(cursor_pos(b.l)) + 1
// @Verif ensures contents_inserted(data, b.l, b.r, old(data), old(b.l), old(b.r), x, old(b.l))
insert :: proc(data: []u8, b: ^Buffer, x: u8) {
	data[b.l] = x
	b.l += 1
}

// @Verif requires buffer_ok(data, b.l, b.r) && b.l > 0
// @Verif ensures buffer_ok(data, b.l, b.r) && cursor_pos(b.l) == old(cursor_pos(b.l)) - 1
// @Verif ensures contents_deleted(data, b.l, b.r, old(data), old(b.l), old(b.r), old(b.l) - 1)
delete_char :: proc(data: []u8, b: ^Buffer) {
	if b.l != 0 {
		b.l -= 1
	}
}
