package counting_sort_modular_wrong

import "core:fmt"
import "core:slice"

/*
Counting sort, modular built-in count_equal strategy. Every element is known to be in 0..<k, so it is
enough to count how often each value occurs and then to write each value as often as it was counted.
From the Toccata gallery, counting_sort.

This version separates the proof into three pieces, each with built-in count_equal at its interface:
count_into (the counting loop), emit_counts (the write loop), and a loop-free wrapper that applies the
counts_give_permutation bridge. The recursive count_below pred appears only inside emit_counts'
loop invariants to track the write position j; no recursive count is carried through any interface.
*/

/* @Verif
// All elements of a are in the range 0..<k.
k_values :: pred(a: []int, k: int) -> bool { forall i in 0..<len(a) :: 0 <= a[i] && a[i] < k }

// How many of the first n elements of a are less than v. Used only inside emit_counts' invariants
// to track the write position j; the helper interfaces use built-in count_equal only.
count_below :: pred(a: []int, v: int, n: Zahl) -> Nat { 0 if n <= 0 else count_below(a, v, n - 1) + (1 if a[n - 1] < v else 0) }

// count_below never exceeds the number of elements it looks at.
count_below_le :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a)
	ensures count_below(a, v, n) <= n
	decreases n
}

// If all of the first n elements are less than v, count_below counts all n of them.
count_below_all :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a) && forall i in 0..<n :: a[i] < v
	ensures count_below(a, v, n) == n
	decreases n
}

// If none of the first n elements is less than v, count_below counts none of them.
count_below_none :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a) && forall i in 0..<n :: v <= a[i]
	ensures count_below(a, v, n) == 0
	decreases n
}

// The elements less than v + 1 are the ones less than v plus the ones equal to v.
count_below_step :: lemma(a: []int, v: int, n: int) {
	requires 0 <= n && n <= len(a) && v < max(int)
	ensures count_below(a, v + 1, n) == count_below(a, v, n) + count_equal(a, v, 0, n)
	decreases n
}

// Writing v at position j changes the count of f in [0, j+1) by exactly (1 if v == f else 0).
count_equal_write :: lemma(a: []int, j, v, f: int) {
	requires 0 <= j && j < len(a)
	ensures count_equal(with_element(a, j, v), f, 0, j + 1) == count_equal(a, f, 0, j) + (1 if v == f else 0)
}

// The bridge: same length + both k_values + count_equal agreement on 0..<k implies is_permutation.
counts_give_permutation :: lemma(a, b: []int, k: int) {
	requires len(a) == len(b)
	requires k_values(a, k) && k_values(b, k)
	requires forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(b, f, 0, len(b))
	ensures is_permutation(a, b)
}

// False mutation: the write adds one only when v == f, not unconditionally.
count_equal_write_wrong :: lemma(a: []int, j, v, f: int) {
	requires 0 <= j && j < len(a)
	ensures count_equal(with_element(a, j, v), f, 0, j + 1) == count_equal(a, f, 0, j) + 1
}

// False mutation: count agreement does not restrict the common length to zero.
counts_give_permutation_wrong :: lemma(a, b: []int, k: int) {
	requires len(a) == len(b)
	requires k_values(a, k) && k_values(b, k)
	requires forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(b, f, 0, len(b))
	ensures is_permutation(a, b) && len(a) == 0
}
*/

// Step 1: count how often each value occurs in a, into c. c must have length k and start zeroed.
// @Verif requires 0 < k && k_values(a, k) && len(c) == k && is_disjoint(a, c)
// @Verif requires forall f in 0..<k :: c[f] == 0
// @Verif ensures forall f in 0..<k :: c[f] == count_equal(a, f, 0, len(a))
count_into :: proc(a: []int, c: []int, k: int) {
	/* @Verif
	invariant forall f in 0..<k :: c[f] == count_equal(a, f, 0, i)
	*/
	for i in 0..<len(a) {
		v := a[i]
		c[v] += 1
	}
}

// Step 2: write each value as often as it was counted, in increasing order, back into a.
// @Verif requires 0 < k && k_values(a, k) && len(c) == k && is_disjoint(a, c)
// @Verif requires forall f in 0..<k :: c[f] == count_equal(a, f, 0, len(a))
// @Verif ensures is_sorted(a)
// @Verif ensures k_values(a, k)
// @Verif ensures forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(old(a), f, 0, len(a))
emit_counts :: proc(a: []int, c: []int, k: int) {
	j := 0
	/* @Verif
	invariant j == count_below(old(a), v, len(a))
	invariant is_sorted(a, 0, j)
	invariant forall e in 0..<j :: 0 <= a[e] && a[e] < v
	invariant forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else 0)
	*/
	for v in 0..<k {
		/* @Verif
		invariant j == count_below(old(a), v, len(a)) + i
		invariant is_sorted(a, 0, j)
		invariant forall e in 0..<j :: 0 <= a[e] && a[e] <= v
		invariant forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else (i if f == v else 0))
		*/
		for i in 0..<c[v] {
			a[j] = v
			j += 1
		}
	}
	assert(j == len(a))
}

// Step 3: loop-free public wrapper. Applies the bridge counts_give_permutation.
// @Verif requires 0 < k && k_values(a, k)
// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
in_place_counting_sort :: proc(a: []int, k: int) {
	c := make([]int, k)
	defer delete(c)
	count_into(a, c, k)
	emit_counts(a, c, k)
}

// Step 2b: write each value as often as it was counted, in increasing order, into b (out-of-place).
// @Verif requires 0 < k && k_values(a, k) && len(c) == k && len(b) == len(a) && is_disjoint(a, b) && is_disjoint(c, b)
// @Verif requires forall f in 0..<k :: c[f] == count_equal(a, f, 0, len(a))
// @Verif ensures is_sorted(b)
// @Verif ensures k_values(b, k)
// @Verif ensures forall f in 0..<k :: count_equal(b, f, 0, len(b)) == count_equal(a, f, 0, len(a))
emit_counts_out :: proc(a, b: []int, c: []int, k: int) {
	j := 0
	/* @Verif
	invariant j == count_below(a, v, len(a))
	invariant is_sorted(b, 0, j)
	invariant forall e in 0..<j :: 0 <= b[e] && b[e] < v
	invariant forall f in 0..<k :: count_equal(b, f, 0, j) == (c[f] if f < v else 0)
	*/
	for v in 0..<k {
		/* @Verif
		invariant j == count_below(a, v, len(a)) + i
		invariant is_sorted(b, 0, j)
		invariant forall e in 0..<j :: 0 <= b[e] && b[e] <= v
		invariant forall f in 0..<k :: count_equal(b, f, 0, j) == (c[f] if f < v else (i if f == v else 0))
		*/
		for i in 0..<c[v] {
			b[j] = v
			j += 1
		}
	}
	assert(j == len(b))
}

// Step 3b: loop-free out-of-place public wrapper.
// @Verif requires 0 < k && k_values(a, k) && len(a) == len(b) && is_disjoint(a, b)
// @Verif ensures is_sorted(b) && is_permutation(a, b)
counting_sort :: proc(a, b: []int, k: int) {
	c := make([]int, k)
	defer delete(c)
	count_into(a, c, k)
	emit_counts_out(a, b, c, k)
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

// odin run playground/mistral/counting_sort_modular_wrong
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
