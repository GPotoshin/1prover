package aoc_attempt_array_of_structs

// Weakness 4: reading through an array-of-structs field is refused, and the
// message blames the struct type rather than the operation. The very same type
// verifies as long as only a scalar field is read, which is what makes the
// message misleading.
//
//   ./odin-prover playground/aoc_2025/attempts/array_of_structs -no-cache -all -jobs:1

Item :: struct {
	value: int,
	count: int,
}

Holder :: struct {
	items: [4]Item,
	other: int,
}

// @Verif ensures result == h.other
read_scalar :: proc(h: Holder) -> (result: int) {
	return h.other
}

// @Verif ensures result == h.items[0].value
read_through_array :: proc(h: Holder) -> (result: int) {
	return h.items[0].value
}

main :: proc() {}
