package list_removal

import "core:fmt"

// odin run test/toccata/list_removal
main :: proc() {
	// nodes have to outlive the call, so they are made one by one instead of from a compound literal
	chain :: proc(values: []int) -> ^Node {
		head: ^Node
		for i := len(values) - 1; i >= 0; i -= 1 {
			n := new(Node)
			n^ = Node{values[i], head}
			head = n
		}
		return head
	}

	values :: proc(l: ^Node) -> [dynamic]int {
		out: [dynamic]int
		for it := l; it != nil; it = it.next do append(&out, it.value)
		return out
	}

	// 1 2 3 4 5, take out the 3
	a := chain([]int{1, 2, 3, 4, 5})
	a = remove1(a, a.next.next)
	fmt.println(values(a))
	assert(len(values(a)) == 4 && a.next.next.value == 4)

	// the same list, the second way
	b := chain([]int{1, 2, 3, 4, 5})
	b = remove2(b, b.next.next)
	fmt.println(values(b))
	assert(len(values(b)) == 4)

	// the head itself: the list becomes 2 3
	c := chain([]int{1, 2, 3})
	c = remove1(c, c)
	fmt.println(values(c))
	assert(len(values(c)) == 2 && first(c) == 2)

	// Equal payloads still have distinct addresses. An alias sees the splice.
	removers := []proc(^Node, ^Node) -> ^Node{remove1, remove2}
	for remove in removers {
		list := chain([]int{7, 7, 7, 7})
		prev, victim, tail := list.next, list.next.next, list.next.next.next
		assert(remove(list, victim) == list)
		assert(list.next == prev && prev.next == tail && victim.next == tail)
	}

	// the last one
	d := chain([]int{1, 2})
	d = remove1(d, d.next)
	assert(len(values(d)) == 1 && d.next == nil && first(d) == 1)
}
