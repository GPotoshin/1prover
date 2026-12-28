package aoc_attempt_slice_alias

// Weakness 2: a slice cannot be copied or swapped between variables, so the
// double-buffer pattern of AoC day 7 part 2 (`active, next = next, active`)
// cannot be verified at all. Two different messages are produced for the same
// limitation.
//
//   ./odin-prover playground/aoc_2025/attempts/slice_alias -no-cache -all -jobs:1

// @Verif requires len(a) <= 10
// @Verif ensures result == len(a)
copy_slice :: proc(a: []int) -> (result: int) {
	b := a
	return len(b)
}

// @Verif requires len(a) <= 10
// @Verif requires len(b) <= 10
// @Verif ensures len(a) == len(b)
swap_slices :: proc(a: []int, b: []int) {
	a, b = b, a
}

main :: proc() {}
