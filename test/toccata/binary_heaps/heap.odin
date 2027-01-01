package binary_heaps

/*
Binary heaps, from the VACID-0 benchmarks, translated from the Why3 proof by Claude Marché and Asma Tafat:
https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_binary_heaps.en.html

The smallest number is always the first one, and the children of number i are 2i + 1 and 2i + 2. The original has an array without
limits and a size next to it, here it is a dynamic array.
*/

/* @Verif
is_heap :: pred(h: []int) { forall i in 1..<len(h) :: h[(i - 1) / 2] <= h[i] }

// How many times is e in it? That says for all e together what the original calls the bag of a heap.
count :: func(h: []int, e: int) -> int { count_equal(h, e, 0, len(h)) }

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
