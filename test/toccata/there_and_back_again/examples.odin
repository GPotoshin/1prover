package there_and_back_again

import "core:fmt"

// odin run test/toccata/there_and_back_again
main :: proc() {
	// the symbolic convolution of [1,2,3] and [10,20,30] is [(1,30),(2,20),(3,10)]
	x := list_of([]int{1, 2, 3})
	y := list_of([]int{10, 20, 30})
	r, rest := convolution_rec(x, y)
	fmt.println("convolution", show_pairs(r), "rest", show(rest))
	assert(show_pairs(r) == [4][2]int{{1, 30}, {2, 20}, {3, 10}, {0, 0}})
	assert(rest == nil)
	assert(show_pairs(convolution(x, y)) == [4][2]int{{1, 30}, {2, 20}, {3, 10}, {0, 0}})

	// a single pair, and the empty case
	one := convolution(list_of([]int{7}), list_of([]int{9}))
	assert(one.a == 7 && one.b == 9 && one.next == nil)
	assert(convolution(nil, nil) == nil)

	// the palindrome puzzle: the lists read the same both ways and the ones that do not
	assert(palindrome([]int{1, 2, 3, 2, 1}))
	assert(palindrome([]int{1, 1}))
	assert(palindrome([]int{5}))
	assert(palindrome([]int{}))
	assert(!palindrome([]int{1, 2, 3, 2, 2}))
	fmt.println("palindrome of", []int{1, 2, 3, 2, 1}, ":", palindrome([]int{1, 2, 3, 2, 1}))
}

list_of :: proc(values: []int) -> ^List {
	head: ^List = nil
	for i := len(values) - 1; i >= 0; i -= 1 {
		head = new_clone(List{values[i], head})
	}
	return head
}

show :: proc(l: ^List) -> [4]int {
	got: [4]int
	n := 0
	for at := l; at != nil && n < 4; at = at.next {
		got[n] = at.value
		n += 1
	}
	return got
}

show_pairs :: proc(p: ^Pair) -> [4][2]int {
	got: [4][2]int
	n := 0
	for at := p; at != nil && n < 4; at = at.next {
		got[n] = {at.a, at.b}
		n += 1
	}
	return got
}
