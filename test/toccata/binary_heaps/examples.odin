package binary_heaps

import "core:fmt"
import "core:math/rand"
import "core:slice"

main :: proc() {
	test_harness()
	for n in 0..<300 {
		a := make([]int, n)
		defer delete(a)
		for &x in a do x = rand.int_max(50) - 25
		b := slice.clone(a)
		defer delete(b)
		heap_sort(a)
		slice.sort(b)
		assert(slice.equal(a, b))
	}
	a := []int{5, 3, 8, -1, 3}
	heap_sort(a)
	fmt.println(a)
}
