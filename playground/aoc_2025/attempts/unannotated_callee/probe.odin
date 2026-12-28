package aoc_attempt_unannotated_callee

// Weakness 1: a caller cannot be verified while any procedure it calls has a
// loop of its own and no clauses. There is no in-place "assume this" knob
// except the `trusted` clause (see ../trusted_callee).
//
//   ./odin-prover playground/aoc_2025/attempts/unannotated_callee -no-cache -all -jobs:1
//
// -> NOT VERIFIED in sum_loop: a loop in a procedure without clauses isn't
//    supported
//    counted_without_clauses calls 'sum_loop' on line 15, which has no
//    clauses, so it is executed there

sum_loop :: proc(a: []int) -> (result: int) {
	for x in a do result += x
	return
}

// @Verif requires len(a) <= 10
// @Verif ensures result >= 0
counted_without_clauses :: proc(a: []int) -> (result: int) {
	return sum_loop(a)
}

main :: proc() {}
