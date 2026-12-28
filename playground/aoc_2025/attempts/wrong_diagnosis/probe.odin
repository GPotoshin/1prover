package aoc_attempt_wrong_diagnosis

// Weakness 9: two cheap refutations are slow and one of them reports a bounds
// failure on a precondition the caller never violates, because the counterexample
// violates a precondition that was left out. The run is honest (WRONG, with the
// input), but 917 ms for `return 0` is a lot, and the missing `0 <= i` case shows
// how easy it is to get a green-looking contract wrong.
//
//   ./odin-prover playground/aoc_2025/attempts/wrong_diagnosis -no-cache -all -jobs:1

/* @Verif
bits :: pred(n: Nat) -> Zahl { 0 if n == 0 else n % 2 + bits(n / 2) }
*/

// @Verif requires value >= 0
// @Verif ensures result == bits(value)
slow_refutation :: proc(value: int) -> (result: int) {
	return 0
}

// @Verif requires forall k in 0..<len(parent) :: 0 <= parent[k] && parent[k] < len(parent)
// @Verif ensures 0 <= result && result < len(parent)
missing_index_precondition :: proc(parent: []int, x: int) -> (result: int) {
	root := x
	for parent[root] != root do root = parent[root]
	return root
}

main :: proc() {}
