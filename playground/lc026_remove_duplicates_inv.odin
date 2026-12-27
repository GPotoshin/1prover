package lc026_inv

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
	/* @Verif
	invariant 1 <= w && w <= r && r <= len(nums)
	invariant forall k in r..<len(nums) :: nums[k] == old(nums[k])
	invariant nums[w - 1] == old(nums[r - 1])
	invariant forall i in 0..<w, j in (i+1)..<w :: nums[i] < nums[j]
	invariant forall k in 0..<w :: exists j in 0..<r :: old(nums[j]) == nums[k]
	invariant forall j in 0..<r :: exists k in 0..<w :: nums[k] == old(nums[j])
	*/
	for r in 1..<len(nums) {
		if nums[r] != nums[w - 1] {
			nums[w] = nums[r]
			w += 1
		}
	}
	return w
}
