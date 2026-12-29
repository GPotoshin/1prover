package main

import "core:fmt"

// The contract uses machine addition. Looking up the complement works
// across wraparound, where moving two sorted cursors can skip a solution.
/* @Verif
requires exists i in 0..<len(nums), j in 0..<len(nums) :: i != j && nums[i] + nums[j] == target
ensures 0 <= result[0] && result[0] < result[1] && result[1] < len(nums)
ensures nums[result[0]] + nums[result[1]] == target
*/
twoSum :: proc(nums: []int, target: int) -> [2]int {
	seen := make(map[int]int)
	defer delete(seen)
	/* @Verif
	invariant forall k in 0..<i :: nums[k] in seen
	invariant forall x: int :: x in seen ==> 0 <= seen[x] && seen[x] < i && nums[seen[x]] == x
	invariant forall j in 0..<i, k in 0..<j :: nums[k] + nums[j] != target
	*/
	for i in 0..<len(nums) {
		want := target - nums[i]
		if want in seen do return {seen[want], i}
		seen[nums[i]] = i
	}
	return {}
}

main :: proc() {
	fmt.println(twoSum({2, 7, 11, 15}, 9))
	assert(twoSum({min(int), min(int), 0}, 0) == [2]int{0, 1})
	assert(twoSum({max(int), 1}, min(int)) == [2]int{0, 1})
}
