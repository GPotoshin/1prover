package lc075_inv

/* @Verif
requires forall k in 0..<len(nums) :: nums[k] == 0 || nums[k] == 1 || nums[k] == 2
ensures is_sorted(nums)
ensures is_permutation(nums, old(nums))
*/
sort_colors :: proc(nums: []int) {
	lo := 0
	mid := 0
	hi := len(nums) - 1
	/* @Verif
	invariant 0 <= lo && lo <= mid && mid <= hi + 1 && hi < len(nums)
	invariant forall k in 0..<lo :: nums[k] == 0
	invariant forall k in lo..<mid :: nums[k] == 1
	invariant forall k in (hi + 1)..<len(nums) :: nums[k] == 2
	invariant forall k in 0..<len(nums) :: nums[k] == 0 || nums[k] == 1 || nums[k] == 2
	invariant is_permutation(nums, old(nums))
	decreases hi - mid + 1
	*/
	for mid <= hi {
		switch nums[mid] {
		case 0:
			nums[lo], nums[mid] = nums[mid], nums[lo]
			lo += 1
			mid += 1
		case 1:
			mid += 1
		case 2:
			nums[mid], nums[hi] = nums[hi], nums[mid]
			hi -= 1
		}
	}
}
