package aoc_attempt_try_finds_bug

// The ergonomics win: `-try` runs thousands of inputs and prints the one that
// breaks the clause. This lower bound has the classic off-by-one (an inclusive
// `hi` treated as exclusive), and a concrete refutation arrives in about 0.6 s:
//
//   ./odin-prover playground/aoc_2025/attempts/try_finds_bug -no-cache -try -jobs:1
//
//   probe.odin:8: WRONG in buggy_lower_bound: the return breaks 'ensures
//   forall i in result..<len(a) :: a[i] >= value'
//     with a = [0], value = 1, it returns 0
//
// @Verif requires len(a) <= 100 && is_sorted(a)
// @Verif ensures 0 <= result && result <= len(a)
// @Verif ensures forall i in 0..<result :: a[i] < value
// @Verif ensures forall i in result..<len(a) :: a[i] >= value
buggy_lower_bound :: proc(a: []int, value: int) -> (result: int) {
	lo, hi := 0, len(a) - 1
	for lo < hi {
		mid := (lo + hi) / 2
		if a[mid] < value {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

main :: proc() {}
