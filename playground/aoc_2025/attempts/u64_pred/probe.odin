package aoc_attempt_u64_pred

// Weakness 6: a pred over u64 parses but cannot be used in a clause, and the
// message is about `decreases`, which is not the problem. The Nat version of
// the same pred works. Bit masks are u64 in the day 10 and day 12 solutions, so
// this rules out bit-level specifications.
//
//   ./odin-prover playground/aoc_2025/attempts/u64_pred -no-cache -all -jobs:1

/* @Verif
bits_nat :: pred(n: Nat) -> Zahl { 0 if n == 0 else n % 2 + bits_nat(n / 2) }
*/

/* @Verif
bits_u64 :: pred(v: u64) -> Zahl { 0 if v == 0 else Zahl(v & 1) + bits_u64(v / 2) }
*/

// @Verif requires value >= 0
// @Verif ensures result == bits_nat(value)
nat_bits :: proc(value: int) -> (result: int) {
	return 0
}

// @Verif ensures result == int(bits_u64(value))
u64_bits :: proc(value: u64) -> (result: int) {
	return 0
}

main :: proc() {}
