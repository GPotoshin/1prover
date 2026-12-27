package quicksort

import "core:fmt"
import "core:slice"

// odin run test/toccata/quicksort

// The examples of the original's Test module, plus the same check for all four sorts.

check :: proc(name: string, sort: proc(a: []int), want: []int) {
	got := slice.clone(want)
	defer delete(got)
	// Sort something else, and check it against the answer.
	sort(got)
	assert(slice.equal(got, want))
	_ = name
}

check_seed :: proc(sort: proc(a: []int, seed: int) -> int, want: []int) {
	got := slice.clone(want)
	defer delete(got)
	sort(got, 12345)
	assert(slice.equal(got, want))
}

main :: proc() {
	want1 := []int{1, 3, 7}
	want2 := []int{-5, 6, 17, 42, 53, 69, 91, 413}

	check("quicksort", quicksort, want1)
	check("quicksort", quicksort, want2)
	check("quicksort3", quicksort3, want1)
	check("quicksort3", quicksort3, want2)
	check("traditional", quicksort_traditional, want1)
	check("traditional", quicksort_traditional, want2)
	check_seed(qs, want1)
	check_seed(qs, want2)

	// Every size, some already sorted, some backwards, some with equal values.
	for n in 0..=40 {
		a := make([]int, n)
		defer delete(a)
		for i in 0..<n do a[i] = (i * 37 + n * 11) % 13
		want := slice.clone(a)
		defer delete(want)
		slice.sort(want)
		for sort in ([]proc(a: []int){quicksort, quicksort3, quicksort_traditional}) {
			got := slice.clone(a)
			defer delete(got)
			sort(got)
			assert(slice.equal(got, want))
		}
		got := slice.clone(a)
		defer delete(got)
		qs(got, n)
		assert(slice.equal(got, want))
	}

	// The bench of the original: sorted, and in this exact order.
	a := make([]int, 8)
	defer delete(a)
	values := []int{53, 91, 17, -5, 413, 42, 69, 6}
	copy(a, values)
	quicksort(a)
	assert(slice.equal(a, want2))
	fmt.println(a)
	assert(a[0] == -5 && a[7] == 413)
}
