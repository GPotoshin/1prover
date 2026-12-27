package lc053

/* @Verif
range_sum :: pred(a: []int, l: int, r: int) -> Zahl {
	0 if r <= l else range_sum(a, l, r - 1) + Zahl(a[r - 1])
}
*/

/* @Verif
requires len(nums) > 0
requires len(nums) <= 100_000
requires forall k in 0..<len(nums) :: -1_000_000 <= nums[k] && nums[k] <= 1_000_000
ensures forall l in 0..<len(nums), r in (l + 1)..=len(nums) :: range_sum(nums, l, r) <= Zahl(result)
ensures exists l in 0..<len(nums), r in (l + 1)..=len(nums) :: range_sum(nums, l, r) == Zahl(result)
*/
max_subarray :: proc(nums: []int) -> int {
	cur := nums[0]
	best := nums[0]
	for i in 1..<len(nums) {
		if cur + nums[i] > nums[i] {
			cur = cur + nums[i]
		} else {
			cur = nums[i]
		}
		if cur > best {
			best = cur
		}
	}
	return best
}
