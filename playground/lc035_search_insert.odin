package lc035

/* @Verif
requires is_sorted(nums)
ensures 0 <= result && result <= len(nums)
ensures forall k in 0..<result :: nums[k] < target
ensures forall k in result..<len(nums) :: nums[k] >= target
*/
search_insert :: proc(nums: []int, target: int) -> int {
	lo := 0
	hi := len(nums)
	for lo < hi {
		mid := lo + (hi - lo) / 2
		if nums[mid] < target {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}
