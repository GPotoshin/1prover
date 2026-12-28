package mistral_guards

import "base:intrinsics"

Payload :: struct { data: [dynamic]u8, count: int }

// @Verif requires len(p.data) > 0
// @Verif ensures result == p.data[len(p.data)-1]
last_byte :: proc(p: Payload) -> u8 { return p.data[len(p.data)-1] }

// @Verif requires len(p.data) > 0
// @Verif ensures result == p.data[1:]
tail_bytes :: proc(p: Payload) -> []u8 { return p.data[1:] }

// @Verif requires len(p.data) > 0
// @Verif ensures p.data[0] == old(p.data[0])
dynamic_write :: proc(p: Payload) { p.data[0] = 0 }

// @Verif ensures !overflow ==> Zahl(product) == Zahl(x) * Zahl(y)
checked_product :: proc(x, y: i128) -> (product: i128, overflow: bool) {
	product, overflow = intrinsics.overflow_mul(x, y)
	return
}

// @Verif requires x == max(i128) && y == 2
// @Verif ensures Zahl(result) == Zahl(x) * Zahl(y)
wrapped_product :: proc(x, y: i128) -> i128 {
	product, _ := intrinsics.overflow_mul(x, y)
	return product
}

Key :: enum { First, Second, Third }
@(rodata) names := [Key]string{.Third = "c", .First = "a", .Second = "b"}
mutable_names := [Key]string{.First = "a", .Second = "b", .Third = "c"}

// @Verif ensures result == (s == "b")
middle :: proc(s: string) -> bool {
	for k in Key.Second..<Key.Third do if names[k] == s do return true
	return false
}

// @Verif ensures result == "b"
mutable_table :: proc() -> string { return mutable_names[Key.Second] }

Tag :: enum u8 { Empty, Full }
Pair :: distinct [2]u64
Packet :: struct #packed { tag: Tag, data: Pair, end: byte }
Padded :: struct { tag: Tag, data: Pair, end: byte }

// @Verif ensures result == 18
packed_size :: proc() -> int { return size_of(Packet) }

// @Verif ensures result == 18
padded_size :: proc() -> int { return size_of(Padded) }

check_boundaries :: proc() {
	p: Payload
	append(&p.data, 4, 5, 6)
	defer delete(p.data)
	assert(last_byte(p) == 6 && len(tail_bytes(p)) == 2)
	dynamic_write(p)
	assert(p.data[0] == 0)
	v, overflow := checked_product(-7, 9)
	assert(v == -63 && !overflow && wrapped_product(max(i128), 2) == -2)
	assert(middle("b") && !middle("a") && !middle("c"))
	mutable_names[.Second] = "changed"
	assert(mutable_table() == "changed")
	assert(packed_size() == 18 && padded_size() > 18)
}

Opaque :: struct { refs: []^Record }
Envelope :: struct { using header: Opaque }

// @Verif ensures result == len(e.refs) && result >= 0
header_length :: proc(e: Envelope) -> int { return len(e.refs) }

// @Verif requires len(e.refs) > 0
// @Verif ensures result
opaque_element :: proc(e: Envelope) -> bool { return e.refs[0] == nil }
