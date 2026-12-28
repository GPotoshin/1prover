package aoc_attempt_nested_slice_param

// Weakness 5: `[]T` where T itself holds a slice cannot be a parameter type.
// This is the AoC day 10 model: `Machine { buttons: []Button }` with
// `Button { mask: u64, lights: []int }`. The error names the outer struct and
// a field, and says only "(like a slice)"; the useful diagnosis appears on the
// inner type.
//
//   ./odin-prover playground/aoc_2025/attempts/nested_slice_param -no-cache -all -jobs:1

Button :: struct {
	mask:   u64,
	lights: []int,
}

Machine :: struct {
	buttons: []Button,
}

// @Verif requires len(bs) <= 4
// @Verif ensures result == len(bs)
count_buttons :: proc(bs: []Button) -> (result: int) {
	return len(bs)
}

// @Verif ensures result == len(m.buttons)
count_buttons_in_struct :: proc(m: Machine) -> (result: int) {
	return len(m.buttons)
}

main :: proc() {}
