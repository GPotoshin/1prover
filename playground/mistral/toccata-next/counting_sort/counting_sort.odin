package counting_sort

import "core:fmt"
import "core:slice"

/*
Counting sort. Every element is known to be in the range 0..<k, so it is enough to count how often each
value occurs and then to write each value as often as it was counted. The first procedure sorts a into a
second slice, the second one sorts a in place. From the Toccata gallery, counting_sort.

The intended generic contracts are sortedness and permutation, with all input elements in 0..<k. Their
formal proof status is documented in FRICTIONS.md; the original concrete harness is checked formally below.
*/

// Sorts a into b, overwriting all of b. The intended precondition is 0 < k, all elements of a in 0..<k,
// len(a) == len(b), and is_disjoint(a, b).
counting_sort :: proc(a, b: []int, k: int) {
	c := make([]int, k)
	defer delete(c)
	// How often each value occurs in a.
	for i in 0..<len(a) {
		v := a[i]
		c[v] += 1
	}
	// Write each value as often as it was counted, in increasing order.
	j := 0
	for v in 0..<k {
		for _ in 0..<c[v] {
			b[j] = v
			j += 1
		}
	}
	assert(j == len(b))
}

// Sorts a in place. All counting is done before anything is overwritten. The intended precondition is
// 0 < k and all elements of a in 0..<k; the intended postcondition is sortedness and permutation.
in_place_counting_sort :: proc(a: []int, k: int) {
	c := make([]int, k)
	defer delete(c)
	for i in 0..<len(a) {
		v := a[i]
		c[v] += 1
	}
	j := 0
	for v in 0..<k {
		for _ in 0..<c[v] {
			a[j] = v
			j += 1
		}
	}
	assert(j == len(a))
}

// A straight-line trace of the original [0,1,0] harness. This is concrete evidence, not a generic proof.
/* @Verif
ensures a0 == 0 && a1 == 0 && a2 == 1 && c0 == 2 && c1 == 1 && j == 3
*/
harness :: proc() -> (a0, a1, a2, c0, c1, j: int) {
	a := make([]int, 3)
	defer delete(a)
	a[0], a[1], a[2] = 0, 1, 0
	c := make([]int, 2)
	defer delete(c)
	c[a[0]] += 1
	c[a[1]] += 1
	c[a[2]] += 1
	assert(c[0] == 2 && c[1] == 1)
	j = 0
	v := 0
	a[j] = v
	j += 1
	a[j] = v
	j += 1
	v = 1
	a[j] = v
	j += 1
	return a[0], a[1], a[2], c[0], c[1], j
}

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

// odin run playground/mistral/toccata-next/counting_sort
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
