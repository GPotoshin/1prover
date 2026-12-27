package lc001_map

/* @Verif
requires forall k in 0..<len(nums) :: -1_000_000_000 <= nums[k] && nums[k] <= 1_000_000_000
requires -1_000_000_000 <= target && target <= 1_000_000_000
requires exists i in 0..<len(nums), j in 0..<len(nums) :: i < j && nums[i] + nums[j] == target
ensures 0 <= result[0] && result[0] < len(nums)
ensures 0 <= result[1] && result[1] < len(nums)
ensures result[0] != result[1]
ensures nums[result[0]] + nums[result[1]] == target
*/
two_sum_map :: proc(nums: []int, target: int) -> [2]int {
	seen: map[int]int
	/* @Verif
	invariant forall k in 0..<i :: nums[k] in seen && 0 <= seen[nums[k]] && seen[nums[k]] < i && nums[seen[nums[k]]] == nums[k]
	invariant forall x: int :: x in seen ==> 0 <= seen[x] && seen[x] < i && nums[seen[x]] == x
	invariant forall a in 0..<i, b in 0..<i :: a < b ==> nums[a] + nums[b] != target
	*/
	for i in 0..<len(nums) {
		need := target - nums[i]
		if idx, ok := seen[need]; ok {
			return {idx, i}
		}
		seen[nums[i]] = i
	}
	return {-1, -1}
}
