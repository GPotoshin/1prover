package fuzz_astra

/*
Fuzz targets for Astra's recent changes (22:52-23:00).
Only using types the prover supports.
Clauses are in fuzz.odin-prover.
*/

// ─── Word order relaxation: overflow edge cases ──────────────────────────

i128_add :: proc(a: i128, b: i128) -> i128 {
	return a + b
}

i128_sub :: proc(a: i128, b: i128) -> i128 {
	return a - b
}

i128_mul :: proc(a: i128, b: i128) -> i128 {
	return a * b
}

// ─── Word order: signed vs unsigned interpretation ───────────────────────

u128_inc :: proc(x: u128) -> u128 {
	return x + 1
}

i128_inc :: proc(x: i128) -> i128 {
	return x + 1
}

// ─── Bounds: interval arithmetic edge cases ──────────────────────────────

u8_to_u16 :: proc(x: u8) -> u16 {
	return u16(x)
}

i8_to_i16 :: proc(x: i8) -> i16 {
	return i16(x)
}

// ─── Bits: shift operations ──────────────────────────────────────────────

shift_left :: proc(x: u64, n: u8) -> u64 {
	return x << n
}

// ─── Values: coercion edge cases ─────────────────────────────────────────

narrow_u16_to_u8 :: proc(x: u16) -> u8 {
	return u8(x)
}

widen_u8_to_u64 :: proc(x: u8) -> u64 {
	return u64(x)
}

// ─── Theorems: recursive procedure ───────────────────────────────────────

factorial :: proc(n: int) -> int {
	if n <= 1 do return 1
	return n * factorial(n - 1)
}

// ─── Expressions: complex expression handling ────────────────────────────

complex_expr :: proc(a: int, b: int, c: int) -> int {
	return (a + b) * c - a / (b + 1)
}

// ─── More i128 edge cases for word_order ─────────────────────────────────

i128_add_small :: proc(a: i128, b: i128) -> i128 {
	return a + b
}

i128_negate :: proc(x: i128) -> i128 {
	return -x
}

i128_abs :: proc(x: i128) -> i128 {
	return x if x >= 0 else -x
}
