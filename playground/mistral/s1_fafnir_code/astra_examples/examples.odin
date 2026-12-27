package astra_examples

/*
Executable examples requested by Astra in C-040.
Clauses are in examples.odin-prover, not here.
*/

// ─── Example 1: Slice field in a record ──────────────────────────────────
// Known limitation: slices can't be struct fields (NOT-GREEN W3).
// This example documents the exact error.

Record_With_Slice :: struct {
	data: []int,
	count: int,
}

sum_readonly :: proc(r: ^Record_With_Slice) -> int {
	sum := 0
	for i in 0..<r.count {
		sum += r.data[i]
	}
	return sum
}

// ─── Example 2: Record with array field (not slice) ─────────────────────
// Arrays CAN be struct fields. This tests read-only access.

Record_With_Array :: struct {
	data: [10]int,
	count: int,
}

sum_array :: proc(r: ^Record_With_Array) -> int {
	sum := 0
	for i in 0..<r.count {
		sum += r.data[i]
	}
	return sum
}

// ─── Example 3: General interval containment ─────────────────────────────
// Widening conversions should always be safe.

u8_inside_u16 :: proc(x: u8) -> u16 {
	return u16(x)
}

i8_inside_i16 :: proc(x: i8) -> i16 {
	return i16(x)
}

u16_inside_u32 :: proc(x: u16) -> u32 {
	return u32(x)
}

int_inside_i64 :: proc(x: int) -> i64 {
	return i64(x)
}

// Narrowing conversions can lose information.
u16_inside_u8 :: proc(x: u16) -> u8 {
	return u8(x)
}

// ─── Example 4: Boundary values ──────────────────────────────────────────
// Test edge cases at type boundaries.

max_u8 :: proc() -> u8 {
	return 255
}

min_i8 :: proc() -> i8 {
	return -128
}

max_i8 :: proc() -> i8 {
	return 127
}
