package binary_heaps

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
heap_sort :: proc(a: []int) {
	h: [dynamic]int
	defer delete(h)
	/* @Verif
	invariant is_heap(h) && len(h) == i
	invariant forall e: int :: count(h, e) == count_equal(a, e, 0, i)
	*/
	for i in 0..<len(a) do insert(&h, a[i])
	/* @Verif
	invariant is_heap(h) && len(h) == len(a) - i
	invariant forall j in 0..<i, k in 0..<len(h) :: a[j] <= h[k]
	invariant forall e: int :: count(h, e) + count_equal(a, e, 0, i) == count_equal(old(a), e, 0, len(a))
	*/
	for i in 0..<len(a) do a[i] = extract_min(&h)
}

// The test from the original
// @Verif
test_harness :: proc() {
	a := make([]int, 3)
	defer delete(a)
	a[0], a[1], a[2] = 42, 13, 42
	heap_sort(a)
}
