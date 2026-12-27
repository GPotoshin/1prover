package lc026

/* @Verif
requires is_sorted(nums)
ensures 0 <= result && result <= len(nums)
ensures len(nums) == 0 ==> result == 0
ensures len(nums) > 0 ==> result >= 1
ensures forall i in 0..<result, j in (i+1)..<result :: nums[i] < nums[j]
ensures forall k in 0..<result :: exists j in 0..<len(nums) :: old(nums[j]) == nums[k]
ensures forall j in 0..<len(nums) :: exists k in 0..<result :: nums[k] == old(nums[j])
*/
remove_duplicates :: proc(nums: []int) -> int {
	if len(nums) == 0 {
		return 0
	}
	w := 1
	for r in 1..<len(nums) {
		if nums[r] != nums[w - 1] {
			nums[w] = nums[r]
			w += 1
		}
	}
	return w
}
