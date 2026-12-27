package counting_sort_generic

import "core:fmt"
import "core:slice"

/*
Counting sort. Every element is known to be in the range 0..<k, so it is enough to count how often each
value occurs and then to write each value as often as it was counted. The first procedure sorts a into a
second slice, the second one sorts a in place. From the Toccata gallery, counting_sort.

This is the generic recursive-count version: recursive count/numlt preds, one combined count invariant per
write loop, and the is_count_equal/eqlt/numlt lemmas. Its formal proof status is documented in FRICTIONS.md.
*/

/* @Verif
// The k_values of the original: all elements of a are in the range 0..<k.
k_values :: pred(a: []int, k: int) -> bool { forall i in 0..<len(a) :: 0 <= a[i] && a[i] < k }

// How many of the first n elements of a equal e. The original's numeq is the built-in count_equal.
count :: pred(a: []int, e: int, n: Zahl) -> Nat { 0 if n <= 0 else count(a, e, n - 1) + (1 if a[n - 1] == e else 0) }

// How many of the first n elements of a are less than v. The numlt of the original.
numlt :: pred(a: []int, v: int, n: Zahl) -> Nat { 0 if n <= 0 else numlt(a, v, n - 1) + (1 if a[n - 1] < v else 0) }

// count and the built-in count_equal agree, for the final is_permutation contract.
is_count_equal :: lemma(a: []int, e: int, n: int) {
	requires 0 <= n && n <= len(a)
	ensures count(a, e, n) == count_equal(a, e, 0, n)
}

// The elements less than v and the ones equal to v are exactly the ones less than v + 1. (The eqlt of the original.)
eqlt :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a)
	ensures numlt(a, v, n) + count(a, v, n) == numlt(a, v + 1, n)
	decreases n
}

// numlt never counts more than the n elements it looks at.
numlt_bound :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a)
	ensures numlt(a, v, n) <= n
	decreases n
}

// If all of the first n elements are less than v, numlt counts all n of them.
numlt_all :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a) && forall i in 0..<n :: a[i] < v
	ensures numlt(a, v, n) == n
	decreases n
}

// If none of the first n elements is less than v, numlt counts none of them.
numlt_none :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a) && forall i in 0..<n :: v <= a[i]
	ensures numlt(a, v, n) == 0
	decreases n
}
*/

// Sorts a into b, overwriting all of b. a and b must not overlap.
// @Verif requires 0 < k && k_values(a, k) && len(a) == len(b) && is_disjoint(a, b)
// @Verif ensures is_sorted(b) && is_permutation(a, b)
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

// Sorts a in place. All counting is done before anything is overwritten.
// @Verif requires 0 < k && k_values(a, k)
// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
in_place_counting_sort :: proc(a: []int, k: int) {
	c := make([]int, k)
	defer delete(c)
	// How often each value occurs in a.
	/* @Verif
	invariant forall x in 0..<k :: c[x] == count(a, x, i)
	*/
	for i in 0..<len(a) {
		v := a[i]
		c[v] += 1
	}
	// Write each value as often as it was counted, in increasing order.
	j := 0
	/* @Verif
	invariant j == numlt(old(a), v, len(a))
	invariant is_sorted(a, 0, j)
	invariant forall e in 0..<j :: 0 <= a[e] && a[e] < v
	invariant forall f in 0..<k :: count(a, f, j) == (c[f] if f < v else 0)
	*/
	for v in 0..<k {
		/* @Verif
		invariant j - i == numlt(old(a), v, len(a))
		invariant is_sorted(a, 0, j)
		invariant forall e in 0..<j :: 0 <= a[e] && a[e] <= v
		invariant forall f in 0..<k :: count(a, f, j) == (c[f] if f < v else (i if f == v else 0))
		*/
		for i in 0..<c[v] {
			a[j] = v
			j += 1
		}
	}
	assert(j == len(a))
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

// odin run playground/mistral/counting_sort_generic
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
