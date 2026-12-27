package proper_cuts

import "core:fmt"

// odin run test/toccata/proper_cuts

list_of :: proc(values: []int) -> ^List(int) {
	result: ^List(int)
	for i := len(values) - 1; i >= 0; i -= 1 do result = new_clone(List(int){values[i], result})
	return result
}

count :: proc(l: ^List($T)) -> int {
	n := 0
	for node := l; node != nil; node = node.rest do n += 1
	return n
}

count_cuts :: proc(c: ^Cuts($T)) -> int {
	n := 0
	for node := c; node != nil; node = node.rest do n += 1
	return n
}

element :: proc(l: ^List($T), i: int) -> T {
	node := l
	for k in 0..<i do node = node.rest
	return node.first
}

same :: proc(a0, b0: ^List($T)) -> bool {
	a, b := a0, b0
	for {
		if a == nil || b == nil do return a == nil && b == nil
		if a.first != b.first do return false
		a, b = a.rest, b.rest
	}
}

has :: proc(c: ^Cuts($T), left, right: ^List(T)) -> bool {
	for node := c; node != nil; node = node.rest {
		if same(node.cut.left, left) && same(node.cut.right, right) do return true
	}
	return false
}

// The left piece of a cut is made of the first k elements in order.
is_prefix :: proc(left: ^List($T), whole: ^List(T)) -> bool {
	rest := whole
	for node := left; node != nil; node = node.rest {
		if rest == nil || rest.first != node.first do return false
		rest = rest.rest
	}
	return true
}

main :: proc() {
	none: ^List(int) = nil
	// The empty list: one cut, with nothing on both sides. These are the original's goals Ge and G3.
	c := proper_cuts_of(none)
	assert(c != nil && c.rest == nil && c.cut.left == nil && c.cut.right == nil)
	assert(has(c, none, none) && count_cuts(c) == 1)

	// [3]: the cut that keeps everything on the right, and the one that keeps it on the left.
	l3 := list_of([]int{3})
	c3 := proper_cuts_of(l3)
	assert(has(c3, none, l3) && has(c3, l3, none))
	assert(count_cuts(c3) == 2)

	// Longer lists: one more cut than there are elements, each a prefix and its rest, all different.
	for n in 0..=6 {
		values := make([]int, n)
		defer delete(values)
		for i in 0..<n do values[i] = i
		l := list_of(values)
		cuts := proper_cuts_of(l)
		assert(count_cuts(cuts) == n + 1)
		for k in 0..=n {
			right := l
			for i in 0..<k do right = right.rest
			found := false
			for node := cuts; node != nil && !found; node = node.rest {
				found = count(node.cut.left) == k && same(node.cut.right, right) && is_prefix(node.cut.left, l)
			}
			assert(found)
		}
		// Every pair in the list is a different one.
		for node := cuts; node != nil; node = node.rest {
			n2 := 0
			for other := cuts; other != nil; other = other.rest {
				if same(node.cut.left, other.cut.left) && same(node.cut.right, other.cut.right) do n2 += 1
			}
			assert(n2 == 1)
		}
	}
	fmt.println(count_cuts(proper_cuts_of(list_of([]int{1, 2, 3}))))
	assert(count_cuts(proper_cuts_of(list_of([]int{1, 2, 3}))) == 4)
}
