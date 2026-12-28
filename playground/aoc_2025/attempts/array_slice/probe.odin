package aoc_attempt_array_slice

// Weakness 3: slicing a local fixed array is refused, and the message differs
// between a statement and a call argument, and between small and large arrays.
// `buf: [8]int; s := buf[:]` and `use(buf[:], i)` are ordinary Odin; day 11
// needs the second form for its memo tables.
//
//   ./odin-prover playground/aoc_2025/attempts/array_slice -no-cache -all -jobs:1

// @Verif requires 0 <= i && i < len(s)
// @Verif ensures result == s[i]
use :: proc(s: []int, i: int) -> (result: int) {
	return s[i]
}

// @Verif requires 0 <= i && i < 8
// @Verif ensures result == 0
statement_slice :: proc(i: int) -> (result: int) {
	buf: [8]int
	s := buf[:]
	return s[i]
}

// @Verif requires 0 <= i && i < 8
// @Verif ensures result == 0
argument_slice_small :: proc(i: int) -> (result: int) {
	buf: [8]int
	return use(buf[:], i)
}

// @Verif requires 0 <= i && i < 128
// @Verif ensures result == 0
argument_slice_large :: proc(i: int) -> (result: int) {
	buf: [128]i64
	return use64(buf[:], i)
}

// @Verif requires 0 <= i && i < len(s)
// @Verif ensures result == s[i]
use64 :: proc(s: []i64, i: int) -> (result: i64) {
	return s[i]
}

main :: proc() {}
