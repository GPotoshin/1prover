package vacid_0_binary_heaps

// Binary heaps in Why3, from the VACID-0 benchmarks (Why3 gallery, examples/vacid_0_binary_heaps.mlw), by Claude Marché
// and Asma Tafat: create, insert and extractMin on a heap, then heapsort on top of them, plus the small test harness the
// original ends with.
//
// The original keeps a heap as (array, size) and states everything about it with bags: model (a, n), min_bag, add, card,
// nb_occ. The smallest number being first is the same as `h[(i-1)/2] <= h[i]` for every i, and a bag is what count_equal
// says element by element, so the model and the three axioms become the preds below. insert has a sift-up and
// extractMin a sift-down, each with its loop invariant, as in the original.

/* @Verif
is_heap :: pred(h: []int) { forall i in 1..<len(h) :: h[(i - 1) / 2] <= h[i] }

// How often e is in h: that is what the bag of the original says, for every e at once.
count :: pred(h: []int, e: int) -> int { count_equal(h, e, 0, len(h)) }

// The first one is the smallest of all of them, which the original derives from is_heap_array.
first_is_smallest :: lemma(h: []int, i: int) {
	requires is_heap(h) && 0 <= i && i < len(h)
	ensures h[0] <= h[i]
	decreases i
}
*/

/* @Verif
requires is_heap(h)
ensures is_heap(h) && len(h) == len(old(h)) + 1
ensures forall e: int :: count(h, e) == count(old(h), e) + (1 if e == x else 0)
*/
insert :: proc(h: ^[dynamic]int, x: int) {
	append(h, x)
	i := len(h) - 1
	// The hole moves up until the parent is not bigger than x, and then x falls into it.
	/* @Verif
	invariant forall j in 1..<len(h) :: j != i || i < len(h) - 1 ==> h[(j - 1) / 2] <= h[j]
	invariant i < len(h) - 1 ==> x < h[i]
	invariant forall e: int :: count(h, e) == count(old(h), e) + (1 if e == h[i] else 0)
	*/
	for i > 0 {
		parent := (i - 1) / 2
		if h[parent] <= x do break
		h[i] = h[parent]
		i = parent
	}
	h[i] = x
}

/* @Verif
requires is_heap(h) && len(h) > 0
ensures is_heap(h) && len(h) == len(old(h)) - 1
ensures result == old(h)[0] && forall i in 0..<len(old(h)) :: result <= old(h)[i]
ensures forall i in 0..<len(h) :: result <= h[i]
ensures forall e: int :: count(old(h), e) == count(h, e) + (1 if e == result else 0)
*/
extract_min :: proc(h: ^[dynamic]int) -> int {
	// @Verif use forall i: int :: first_is_smallest(h, i)
	smallest := h[0]
	last := pop(h)
	if len(h) == 0 do return smallest
	i := 0
	// The last one goes down into the hole left by the smallest, following the smaller child.
	/* @Verif
	invariant i < len(h)
	invariant i > 0 ==> h[(i - 1) / 2] < last
	invariant forall j in 0..<len(h) :: smallest <= h[j]
	invariant forall e: int :: count(h, e) + (1 if e == smallest else 0) + (1 if e == last else 0) == count(old(h), e) + (1 if e == h[i] else 0)
	*/
	for 2 * i + 1 < len(h) {
		child := 2 * i + 1
		if child + 1 < len(h) && h[child + 1] < h[child] do child += 1
		if last <= h[child] do break
		h[i] = h[child]
		i = child
	}
	h[i] = last
	return smallest
}

/* @Verif
ensures is_sorted(a) && is_permutation(old(a), a)
*/
heap_sort :: proc(a: []int) {
	h := make([dynamic]int, 0)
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

// The test the original ends with.
// @Verif
test_harness :: proc() {
	a := make([]int, 3)
	defer delete(a)
	a[0], a[1], a[2] = 42, 13, 42
	heap_sort(a)
}
