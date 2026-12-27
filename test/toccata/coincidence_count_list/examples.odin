package coincidence_count_list

import "core:fmt"

// odin run test/toccata/coincidence_count_list
main :: proc() {
	list :: proc(numbers: ..int) -> (l: ^List(int)) {
		#reverse for x in numbers do l = new_clone(List(int){x, l})
		return
	}
	both := coincidences(list(1, 3, 4, 7, 9), list(0, 3, 5, 7, 8, 9), proc(a, b: int) -> bool { return a < b })
	for x in ([]int{3, 7, 9}) {
		fmt.println(both.value)
		assert(both.value == x)
		both = both.next
	}
	assert(both == nil)
}
