package advent

// How few packages have exactly this weight together?

NOT_POSSIBLE :: 1000000

/* @Verif
// Some of the first n packages, and it are count of them
is_group :: pred(weights: []int, n, weight, count: Zahl) -> bool {
	weight == 0 && count == 0 if n <= 0 else
		is_group(weights, n - 1, weight, count) || is_group(weights, n - 1, weight - weights[n - 1], count - 1)
}
group_is_small :: lemma(weights: []int, n: int, weight, count: Zahl) {
	requires 0 <= n && n <= len(weights) && forall i in 0..<len(weights) :: 0 < weights[i]
	requires is_group(weights, n, weight, count)
	ensures 0 <= weight && 0 <= count && count <= n
}
*/

// @Verif requires 0 <= n && n <= len(weights) && n < NOT_POSSIBLE
// @Verif requires forall i in 0..<len(weights) :: 0 < weights[i]
// @Verif ensures 0 <= result && result <= NOT_POSSIBLE && (result == NOT_POSSIBLE || result <= n && is_group(weights, n, weight, result))
// @Verif ensures forall count: Zahl :: is_group(weights, n, weight, count) ==> result <= count && result != NOT_POSSIBLE
fewest :: proc(weights: []int, n, weight: int) -> int {
	if n == 0 do return 0 if weight == 0 else NOT_POSSIBLE
	best := fewest(weights, n - 1, weight)
	if weights[n - 1] > weight do return best
	other := fewest(weights, n - 1, weight - weights[n - 1])
	return best if other == NOT_POSSIBLE else min(best, other + 1)
}
