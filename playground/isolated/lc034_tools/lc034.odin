package lc034_check

/* @Verif
requires is_sorted(nums)
requires target >= -1_000_000
ensures 0 <= result && result <= len(nums)
ensures forall k in 0..<result :: nums[k] < target
ensures forall k in result..<len(nums) :: nums[k] >= target
*/
lower_bound :: proc(nums: []int, target: int) -> int {
	lo := 0
	hi := len(nums)
	/* @Verif
	invariant 0 <= lo && lo <= hi && hi <= len(nums)
	invariant forall k in 0..<lo :: nums[k] < target
	invariant forall k in hi..<len(nums) :: nums[k] >= target
	decreases hi - lo
	*/
	for lo < hi {
		mid := lo + (hi - lo) / 2
		// @Verif assert 0 <= mid && mid < len(nums)
		if nums[mid] < target {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}
