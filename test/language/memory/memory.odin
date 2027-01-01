package memory

// The same bytes read as something else, and types without a name

Word :: struct #raw_union { number: u32, parts: [4]u8, halves: [2]u16, signed: i32 }

// @Verif ensures result.number == n && result.signed == i32(n)
made :: proc(n: u32) -> Word { return {number = n} }

// @Verif ensures result == u8(n & 255)
lowest :: proc(n: u32) -> u8 {
	w: Word
	w.number = n
	return w.parts[0]
}

// Only these two bytes are written.
// @Verif ensures result == n & 0xffff0000 | u32(x)
with_half :: proc(n: u32, x: u16) -> u32 {
	w := Word{number = n}
	w.halves[0] = x
	return w.number
}

// @Verif ensures result == w.number >> 24
highest :: proc(w: Word) -> u32 { return u32(w.parts[3]) }

// @Verif ensures w.parts[2] == 7 && w.parts[1] == old(w.parts[1])
change :: proc(w: ^Word) { w.parts[2] = 7 }

// @Verif ensures result == u32(a[0]) | u32(a[1]) << 8 | u32(a[2]) << 16 | u32(a[3]) << 24
together :: proc(a: [4]u8) -> u32 { return transmute(u32)a }

// @Verif ensures transmute(u32)result == n
apart :: proc(n: u32) -> [4]u8 { return transmute([4]u8)n }

// @Verif ensures result == (n if n > 0 else 0)
value_of :: proc(n: int) -> int {
	x: union { int, string }
	if n > 0 do x = n
	else do x = "none"
	#partial switch v in x {
	case int: return v
	}
	return 0
}

// @Verif ensures result == (x == nil)
is_empty :: proc(x: union { int, bool }) -> bool { return x == nil }

Box :: struct {
	content: union { f32, int },
	place: struct { x, y: int },
}

// @Verif ensures result.content.(int) == n && result.place.x == n && result.place.y == 0
boxed :: proc(n: int) -> Box { return {content = n, place = {x = n}} }

// The blanks don't matter.
// @Verif ensures result.content == x
passed :: proc(x: union{f32,int}) -> Box { return {content = x} }

// @Verif requires w != nil
// @Verif ensures result == w.number
read :: proc(w: ^Word) -> u32 { return u32(w.halves[0]) | u32(w.halves[1]) << 16 }

// @Verif ensures result == (a[1].number & 0xff == 0)
of_array :: proc(a: [3]Word) -> bool { return a[1].parts[0] == 0 }

// The names for the bits of a number
Header :: bit_field u16 {
	kind:    u8   | 3,
	is_last: bool | 1,
	shift:   int  | 4,
	size:    u16  | 8,
}

// @Verif ensures result.kind == kind & 7 && result.size == 0 && !result.is_last
with_kind :: proc(kind: u8) -> Header {
	h: Header
	h.kind = kind
	return h
}

// @Verif ensures result.size == h.size && result.kind == h.kind && result.shift == h.shift && result.is_last
last :: proc(h: Header) -> Header {
	h := h
	h.is_last = true
	return h
}

// @Verif ensures h.size < 256 && h.kind < 8 && -8 <= h.shift && h.shift < 8
limits :: proc(h: Header) {}

// @Verif ensures result == h.kind
by_hand :: proc(h: Header) -> u8 { return u8(transmute(u16)h & 7) }

// @Verif ensures result == Header{kind = 2, is_last = true, shift = -1, size = 200}
literal :: proc() -> Header { return {kind = 2, is_last = true, shift = -1, size = 200} }

// @Verif ensures h.size == 0 && h.kind == old(h.kind)
clear_size :: proc(h: ^Header) { h.size = 0 }
