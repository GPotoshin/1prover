package array_of_list

import "core:fmt"

main :: proc() {
	context.allocator = context.temp_allocator
	list: ^List(int)
	for n in 0..<100 {
		a := array_of_list(list)
		assert(len(a) == n)
		for x, i in a do assert(x == (n - 1 - i) * 7)
		list = new_clone(List(int){n * 7, list})
	}
	fmt.println(array_of_list(list)[:5], "are the first of", length(list))
}
