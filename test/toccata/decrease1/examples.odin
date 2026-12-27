package decrease1

import "core:fmt"

// odin run test/toccata/decrease1
// The runtime checks of the two searches against the first zero counted naively, from every starting point, as in the Why3
// main. The arrays do not satisfy decrease1 alone, so each one is checked against the contract first.

// The requires of search and search_rec, as a runtime check for the tests below.
contract_holds :: proc(a: []int) -> bool {
	for k in a do if k > max(int) - len(a) do return false
	for i in 0..<len(a) - 1 do if a[i + 1] < a[i] - 1 do return false
	return true
}

main :: proc() {
	arrays := [][]int{
		{},
		{0},
		{1},
		{2, 1},
		{0, 0, 0},
		{1, 2, 3},
		{5, 4, 3, 2, 1},
		{3, 2, 1, 0},
		{2, 1, 0},
		{4, 3, 2, 1, 0},
		{0, 1, 2},
		{1, 0, 5, 4},
		{-1, -2, -1, 0},
		{-3, -2, -1, 0},
		{2, 1, 0, -1, 0},
	}
	for a in arrays {
		assert(contract_holds(a))
		at := search(a)
		assert(at == search_rec(a, 0))
		// The first zero, counted naively.
		first := -1
		for x, j in a {
			if x == 0 {
				first = j
				break
			}
		}
		assert(at == first)
		// From every starting point search_rec finds the first zero at or after it.
		for i in 0..=len(a) {
			want := -1
			for j in i..<len(a) {
				if a[j] == 0 {
					want = j
					break
				}
			}
			assert(search_rec(a, i) == want)
		}
	}
	// Starting beyond the end finds nothing.
	assert(search_rec([]int{1, 0}, 5) == -1)
	assert(search_rec([]int{}, 3) == -1)
	fmt.println("ok")
}
