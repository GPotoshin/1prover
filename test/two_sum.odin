package main

import "core:fmt"
import "core:slice"

pair_less :: proc(a, b: [2]int) -> bool {
	if a[0] != b[0] {
		return a[0] < b[0]
	}
	return a[1] < b[1]
}

//Ist Approach
/* @Verif
requires exists i in 0..<len(nums), j in 0..<len(nums) :: i != j && nums[i] + nums[j] == target
ensures result[0] != result[1] && nums[result[0]] + nums[result[1]] == target
*/
twoSum :: proc(nums: []int, target: int) -> [2]int {
	v: [dynamic][2]int
	// @Verif invariant forall k in 0..<i :: v[k] == {nums[k], k}
	for i in 0..<len(nums) {
		append(&v, {nums[i],i})
	}
	slice.sort_by(v[:], pair_less)
	i: int
	j := len(v) - 1
	idx1 := 0
	idx2 := 0
	// @Verif invariant 0 <= i && j < len(v) && exists a in i..=j, b in i..=j :: a < b && v[a][0] + v[b][0] == target
	for i < j {
		if v[i][0]+v[j][0] == target {
			idx1=v[i][1]
			idx2=v[j][1]
			break
		}
		if v[i][0]+v[j][0] < target do i += 1
		if v[i][0]+v[j][0] > target do j -= 1
	}
	return {idx1,idx2}
}

main :: proc() {
	fmt.println(twoSum({2,7,11,15}, 9))
}
