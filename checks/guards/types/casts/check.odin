package main

// @Verif requires x == 256
// @Verif ensures result == 0
narrow :: proc(x: int) -> u8 { return u8(x) }

// @Verif requires x == 256
// @Verif ensures result == 0
cast_syntax :: proc(x: int) -> u8 { return cast(u8)x }

// @Verif requires x == -513
// @Verif ensures result == 255
negative :: proc(x: int) -> u8 { return u8(x) }

// @Verif requires x == 128
// @Verif ensures result == -128
signed :: proc(x: u8) -> i8 { return i8(x) }

// @Verif requires x == -1
// @Verif ensures result == 65535
extend :: proc(x: i8) -> u16 { return u16(x) }

// @Verif requires x == 255
// @Verif ensures result == 255
widen :: proc(x: u8) -> i16 { return i16(x) }

// @Verif requires x == -1
// @Verif ensures result == -1
round_trip :: proc(x: int) -> int { return int(u64(x)) }

// @Verif requires x == -1
// @Verif ensures result == 255
low_bits :: proc(x: int) -> int { return int(u64(x) & 255) }

// @Verif requires x == 255
// @Verif ensures result == 0
wrap_first :: proc(x: u8) -> int { return int(x + 1) }

// @Verif requires x == 255
// @Verif ensures result == 256
widen_first :: proc(x: u8) -> int { return int(x) + 1 }

main :: proc() {
	assert(narrow(256) == 0)
	assert(cast_syntax(256) == 0)
	assert(negative(-513) == 255)
	assert(signed(128) == -128)
	assert(extend(-1) == 65535)
	assert(widen(255) == 255)
	assert(round_trip(-1) == -1)
	assert(low_bits(-1) == 255)
	assert(wrap_first(255) == 0)
	assert(widen_first(255) == 256)
}
