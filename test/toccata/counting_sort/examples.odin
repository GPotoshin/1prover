package counting_sort

import "core:fmt"
import "core:slice"

// odin run test/toccata/counting_sort
// The runtime checks of both variants against slice.sort, then the harness of the original: k = 2, and [0, 1, 0] becomes
// [0, 0, 1]. The seeds are the sizes and the ranges, so the run is the same every time.

// Both variants must produce want, and counting_sort must leave a alone.
check_both :: proc(a: []int, k: int, want: []int) {
	original := slice.clone(a)
	defer delete(original)

	got := slice.clone(a)
	defer delete(got)
	in_place_counting_sort(got, k)
	assert(slice.equal(got, want))
	assert(slice.is_sorted(got))

	out := make([]int, len(a))
	defer delete(out)
	counting_sort(a, out, k)
	assert(slice.equal(out, want))
	assert(slice.is_sorted(out))
	assert(slice.equal(a, original))
}

// odin run test/toccata/counting_sort
main :: proc() {
	// The harness of the original: k = 2, and [0, 1, 0] becomes [0, 0, 1].
	a := []int{0, 1, 0}
	in_place_counting_sort(a, 2)
	assert(slice.equal(a, []int{0, 0, 1}))

	b := make([]int, 3)
	defer delete(b)
	counting_sort([]int{0, 1, 0}, b, 2)
	assert(slice.equal(b, []int{0, 0, 1}))

	// Edge cases: empty, one element, all the same, k = 1, sorted, backwards, gaps, boundary values.
	check_both([]int{}, 1, []int{})
	check_both([]int{}, 5, []int{})
	check_both([]int{0}, 1, []int{0})
	check_both([]int{4}, 5, []int{4})
	check_both([]int{0, 0, 0}, 1, []int{0, 0, 0})
	check_both([]int{2, 2, 2, 2}, 3, []int{2, 2, 2, 2})
	check_both([]int{0, 1, 2, 2, 3}, 4, []int{0, 1, 2, 2, 3})
	check_both([]int{3, 2, 1, 0}, 4, []int{0, 1, 2, 3})
	check_both([]int{5, 0, 3, 3, 1, 5, 0, 2}, 6, []int{0, 0, 1, 2, 3, 3, 5, 5})
	check_both([]int{1, 0, 1, 0, 1, 0}, 2, []int{0, 0, 0, 1, 1, 1})
	check_both([]int{0, 9, 0, 9, 5}, 10, []int{0, 0, 5, 9, 9})

	// Cross-check against slice.sort on deterministic slices of many sizes and ranges.
	for k in ([]int{1, 2, 3, 7, 16}) {
		for n in ([]int{0, 1, 2, 5, 17, 64}) {
			src := make([]int, n)
			defer delete(src)
			for i in 0..<n do src[i] = (i * 7 + n * 3 + k) % k
			want := slice.clone(src)
			defer delete(want)
			slice.sort(want)
			check_both(src, k, want)
		}
	}
	fmt.println("ok")
}
