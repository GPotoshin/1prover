package lc283

/* @Verif
count_nonzero :: pred(a: []int, n: int) -> Zahl {
	0 if n <= 0 else count_nonzero(a, n - 1) + (1 if a[n - 1] != 0 else 0)
}
*/

/* @Verif
ensures is_permutation(nums, old(nums))
ensures exists k in 0..=len(nums) :: (forall i in 0..<k :: nums[i] != 0) && (forall i in k..<len(nums) :: nums[i] == 0)
*/
move_zeroes :: proc(nums: []int) {
	w := 0
	for r in 0..<len(nums) {
		if nums[r] != 0 {
			nums[w], nums[r] = nums[r], nums[w]
			w += 1
		}
	}
}
