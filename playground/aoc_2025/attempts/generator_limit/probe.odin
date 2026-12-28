package aoc_attempt_generator_limit

// Weakness 7: when a hidden loop invariant is the real problem, the prover
// reports "it couldn't be tried: none of N inputs satisfies the requires" and
// the primary complaint points somewhere else. The isolated precondition here
// is fine on its own (see the second proc), so the failing input search is
// about the state after some loop iterations, not about the requires itself.
//
// This is the day 3 greedy (`max_joltage_part2`) reduced to its core.
//
//   ./odin-prover playground/aoc_2025/attempts/generator_limit -no-cache -all -jobs:1

// The isolated form of the same precondition proves at once.
// @Verif requires 12 <= len(a) && len(a) <= 100
// @Verif requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 9
// @Verif ensures result == a[11]
isolated :: proc(a: []int) -> (result: int) {
	return a[11]
}

// The greedy shape: the index chosen in the previous round bounds the window of
// the next one, and that relation is the invariant the prover must find.
// @Verif requires 12 <= len(a) && len(a) <= 100
// @Verif requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 9
// @Verif ensures result >= 0
// @Verif ensures result < 1_000_000_000_000
greedy :: proc(a: []int) -> (result: int) {
	start := 0
	for offset in 0..<12 {
		remaining := 12 - offset
		last := len(a) - remaining
		best := start
		for i in start..<last + 1 {
			if a[i] > a[best] do best = i
		}
		result = result * 10 + a[best]
		start = best + 1
	}
	return
}

main :: proc() {}
