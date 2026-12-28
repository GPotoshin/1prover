package aoc_attempt_trusted_callee

// The workaround for weakness 1: a callee marked `trusted` can be called from a
// verified procedure without clauses of its own. It is reported as trusted
// rather than proved, which is the honest answer.
//
//   ./odin-prover playground/aoc_2025/attempts/trusted_callee -no-cache -all -jobs:1

/* @Verif trusted
ensures result >= 0
*/
sum_loop :: proc(a: []int) -> (result: int) {
	for x in a do result += x
	return
}

// @Verif requires len(a) <= 10
// @Verif ensures result >= 0
counted_with_trust :: proc(a: []int) -> (result: int) {
	return sum_loop(a)
}

main :: proc() {}
