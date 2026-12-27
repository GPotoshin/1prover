package insertion_sort_list

import "core:fmt"

// odin run test/toccata/insertion_sort_list
main :: proc() {
	values := [?]int{4, 1, 3, 1, 2}
	list := of_slice(values[:])
	sorted := insertion_sort(list)
	out: [5]int
	to_slice(sorted, out[:])
	fmt.println(out)
	assert(out == [5]int{1, 1, 2, 3, 4})

	// The empty list and a one-element list go through the same two procedures.
	assert(insertion_sort((^List)(nil)) == nil)
	one := of_slice([]int{7})
	one_out: [1]int
	to_slice(insertion_sort(one), one_out[:])
	assert(one_out == [1]int{7})

	// Already sorted, and the other way round.
	down := of_slice([]int{9, 5, 5, 0})
	down_out: [4]int
	to_slice(insertion_sort(down), down_out[:])
	assert(down_out == [4]int{0, 5, 5, 9})
}

of_slice :: proc(a: []int) -> ^List {
	head: ^List = nil
	for v in a {
		head = new_clone(List{value = v, next = head})
	}
	return head
}

to_slice :: proc(l: ^List, out: []int) -> int {
	i := 0
	for node := l; node != nil; node = node.next {
		out[i] = node.value
		i += 1
	}
	return i
}
