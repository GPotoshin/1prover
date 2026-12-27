package cursor_examples

import "core:fmt"

// odin run test/toccata/cursor_examples
main :: proc() {
	l: ^List(int)
	for x in ([]int{1, 2, 3, 4}) do l = new_clone(List(int){x, l})
	fmt.println(list_sum(l), slice_sum([]int{1, 2, 3, 4}))
	assert(list_sum(l) == 10 && list_sum(nil) == 0 && slice_sum([]int{1, 2, 3, 4}) == 10)
	harness()
}
