package vstte12_two_way_sort

import "core:fmt"

// odin run test/toccata/vstte12_two_way_sort
main :: proc() {
	sorted_case :: proc(a: []bool) -> bool {
		for i in 0 ..< len(a) {
			for j in i ..< len(a) {
				if a[i] == true && a[j] == false do return false
			}
		}
		return true
	}

	for a in ([][]bool{
		{},
		{false},
		{true},
		{true, false},
		{false, true},
		{true, true, false, false, true, false},
		{false, false, false},
		{true, true, true},
	}) {
		b := make([]bool, len(a))
		copy(b, a)
		two_way_sort(b)
		fmt.println(b)
		assert(sorted_case(b))
		assert(len(b) == len(a))
		// the multiset of values is unchanged only if the counts agree
		for v in ([2]bool{false, true}) {
			before, after := 0, 0
			for x in a do if x == v do before += 1
			for x in b do if x == v do after += 1
			assert(before == after)
		}
	}

	a := []bool{true, false, true, false}
	two_way_sort(a)
	fmt.println(a)
	assert(a[0] == false && a[1] == false && a[2] == true && a[3] == true)
}
