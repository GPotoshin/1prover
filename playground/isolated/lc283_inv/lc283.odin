package lc283_inv

/* @Verif
ensures is_permutation(nums, old(nums))
ensures exists k in 0..=len(nums) :: (forall i in 0..<k :: nums[i] != 0) && (forall i in k..<len(nums) :: nums[i] == 0)
*/
move_zeroes :: proc(nums: []int) {
	w := 0
	/* @Verif
	invariant 0 <= w && w <= r && r <= len(nums)
	invariant forall i in 0..<w :: nums[i] != 0
	invariant forall i in w..<r :: nums[i] == 0
	invariant is_permutation(nums, old(nums))
	*/
	for r in 0..<len(nums) {
		if nums[r] != 0 {
			nums[w], nums[r] = nums[r], nums[w]
			w += 1
		}
	}
}
