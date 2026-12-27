package lc034

/* @Verif
requires is_sorted(nums)
ensures 0 <= result && result <= len(nums)
ensures forall k in 0..<result :: nums[k] < target
ensures forall k in result..<len(nums) :: nums[k] >= target
*/
lower_bound :: proc(nums: []int, target: int) -> int {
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

/* @Verif
requires is_sorted(nums)
ensures 0 <= result && result <= len(nums)
ensures forall k in 0..<result :: nums[k] <= target
ensures forall k in result..<len(nums) :: nums[k] > target
*/
upper_bound :: proc(nums: []int, target: int) -> int {
	lo := 0
	hi := len(nums)
	for lo < hi {
		mid := lo + (hi - lo) / 2
		if nums[mid] <= target {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

/* @Verif
requires is_sorted(nums)
ensures (result[0] == -1 && result[1] == -1) ==> forall k in 0..<len(nums) :: nums[k] != target
ensures result[0] != -1 ==> (
	0 <= result[0] && result[0] <= result[1] && result[1] < len(nums) &&
	(forall k in 0..<result[0] :: nums[k] < target) &&
	(forall k in result[0]..=result[1] :: nums[k] == target) &&
	(forall k in (result[1] + 1)..<len(nums) :: nums[k] > target)
)
*/
search_range :: proc(nums: []int, target: int) -> [2]int {
	l := lower_bound(nums, target)
	if l == len(nums) || nums[l] != target {
		return {-1, -1}
	}
	r := upper_bound(nums, target) - 1
	return {l, r}
}
