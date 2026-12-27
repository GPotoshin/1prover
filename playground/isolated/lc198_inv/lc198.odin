package lc198_inv

/* @Verif
opt :: pred(a: []int, n: int) -> Zahl {
	0 if n <= 0 else (Zahl(a[0]) if n == 1 else (
		opt(a, n - 1) if opt(a, n - 1) >= opt(a, n - 2) + Zahl(a[n - 1]) else opt(a, n - 2) + Zahl(a[n - 1])
	))
}
*/

/* @Verif
requires len(nums) <= 100_000
requires forall k in 0..<len(nums) :: 0 <= nums[k] && nums[k] <= 1_000_000
ensures Zahl(result) == opt(nums, len(nums))
*/
rob :: proc(nums: []int) -> int {
	prev2 := 0
	prev1 := 0
	/* @Verif
	invariant 0 <= i && i <= len(nums)
	invariant Zahl(prev1) == opt(nums, i)
	invariant i == 0 || Zahl(prev2) == opt(nums, i - 1)
	invariant 0 <= prev1 && Zahl(prev1) <= 1_000_000 * Zahl(i)
	invariant 0 <= prev2 && Zahl(prev2) <= 1_000_000 * Zahl(i)
	*/
	for x, i in nums {
		take := prev2 + x
		next := take if take > prev1 else prev1
		prev2 = prev1
		prev1 = next
	}
	return prev1
}
