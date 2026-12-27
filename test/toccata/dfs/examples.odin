package dfs

import "core:fmt"

// odin run test/toccata/dfs
main :: proc() {
	left, right := []int{1, 3, -1, 0, 2}, []int{-1, 1, 4, -1, -1}
	found := reachable(left, right, 0)
	fmt.println(found)
	for expected, i in ([]bool{true, true, false, true, false}) do assert(found[i] == expected)
}
