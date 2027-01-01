package memory

Word :: struct #raw_union { number: u32, parts: [4]u8 }
Number :: struct #raw_union { x: f32, bits: u32 }

// @Verif ensures result == u8(n >> 24)
lowest_wrong :: proc(n: u32) -> u8 {
	w: Word
	w.number = n
	return w.parts[0]
}

// @Verif ensures result == n
kept_wrong :: proc(n: u32) -> u32 {
	w := Word{number = n}
	w.parts[1] = 0
	return w.number
}

// @Verif ensures result == w.number
half_wrong :: proc(w: Word) -> u32 { return u32(w.parts[0]) | u32(w.parts[1]) << 8 }

// @Verif ensures 1 == 2
nothing_wrong :: proc(w: Word) {}

// It changes the other field as well.
// @Verif ensures w.number == old(w.number)
change_wrong :: proc(w: ^Word) { w.parts[2] = 7 }

// @Verif ensures result.x == result.x
nan_wrong :: proc(bits: u32) -> Number { return {bits = bits} }

// @Verif ensures result.bits == 1
one_wrong :: proc() -> Number { return {x = 1} }

// @Verif ensures result
all_wrong :: proc(a: [2]u16) -> bool { return transmute(u32)a < 1 << 16 }

/* @Verif
different_wrong :: lemma(w: Word) { ensures w.number == 0 ==> w.parts[0] == 1 }
free_wrong :: lemma(a: u8) { ensures exists w: Word :: w.number == 0 && w.parts[0] == 1 }
*/

// @Verif ensures result == 0
variant_wrong :: proc(x: union { int, bool }) -> int { return x.(int) or_else 0 }

Header :: bit_field u16 { kind: u8 | 3, is_last: bool | 1, shift: int | 4, size: u16 | 8 }

// @Verif ensures result.kind == kind
kind_wrong :: proc(kind: u8) -> Header { return {kind = kind} }

// @Verif ensures result.shift == n
shift_wrong :: proc(n: int) -> Header { return {shift = n} }

// @Verif ensures h.kind != 7
limit_wrong :: proc(h: Header) {}

// @Verif ensures result == 0
by_hand_wrong :: proc(h: Header) -> u16 { return transmute(u16)h & 7 }

// @Verif ensures h.size == old(h.size)
size_wrong :: proc(h: ^Header) { h.size += 1 }

/* @Verif
high_wrong :: lemma(h: Header) { ensures exists g: Header :: g.kind == 9 }
array_wrong :: lemma(a: [2]Word) { ensures a[0].number == 0 ==> a[0].parts[1] == 1 }
*/
