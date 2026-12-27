package mergesort_array

/*
Mergesort over arrays, Why3 gallery entry `mergesort_array`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_array.en.html).

The Why3 file is four modules: Merge (merge and merge_using), TopDownMergesort, BottomUpMergesort and
NaturalMergesort. All four are here, in the same order.

Why3's `elt` with an abstract `le` is `int` with `<=`; `sorted_sub a lo hi` is `is_sorted(a, lo, hi)`;
`permut`/`permut_all`/`permut_sub` are `is_permutation`; and the multiset count `occ v a lo hi` is
`count_equal(a, v, lo, hi)`.

Two things the Why3 proof uses are not available: the labels (`a at N`, `a at L`) that let a goal talk
about the array at an intermediate point, and `permut_sub` as a statement about one range of an array
that is otherwise untouched. The three-argument `is_permutation(old(a), a, l, r)` covers most of it, and
the rest is stated as the element-wise equality of the untouched parts, which is what `permut_sub`
reduces to when the outside really is untouched.
*/

// copy dst[dst_off..] from src[src_off..], n elements: Why3's `blit`
/* @Verif
requires is_disjoint(dst, src)
requires 0 <= dst_off && dst_off <= len(dst) && 0 <= src_off && src_off <= len(src)
requires 0 <= n && n <= len(dst) - dst_off && n <= len(src) - src_off
ensures forall i in 0..<n :: dst[dst_off + i] == src[src_off + i]
ensures forall i in 0..<len(dst) :: (i < dst_off || dst_off + n <= i) ==> dst[i] == old(dst)[i]
*/
blit :: proc(dst, src: []int, dst_off, src_off, n: int) {
	for i in 0..<n {
		dst[dst_off + i] = src[src_off + i]
	}
}

// merges the two sorted halves tmp[l..m) and tmp[m..r) into a[l..r)
/* @Verif
requires is_disjoint(tmp, a)
requires 0 <= l && l < r && l <= m && m <= r && r <= len(tmp) && len(tmp) == len(a)
requires is_sorted(tmp, l, m) && is_sorted(tmp, m, r)
ensures is_sorted(a, l, r)
ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(tmp, v, l, m) + count_equal(tmp, v, m, r)
ensures forall i in 0..<len(a) :: (i < l || r <= i) ==> a[i] == old(a)[i]
*/
merge :: proc(tmp, a: []int, l, m, r: int) {
	i, j := l, m
	/* @Verif
	invariant l <= i && i <= m && m <= j && j <= r
	invariant i - l + j - m == k - l
	invariant is_sorted(a, l, k)
	invariant forall x in l..<k, y in i..<m :: a[x] <= tmp[y]
	invariant forall x in l..<k, y in j..<r :: a[x] <= tmp[y]
	invariant forall x in 0..<len(a) :: (x < l || r <= x) ==> a[x] == old(a)[x]
	*/
	for k in l..<r {
		if i < m && (j == r || tmp[i] <= tmp[j]) {
			a[k] = tmp[i]
			i += 1
		} else {
			a[k] = tmp[j]
			j += 1
		}
	}
}

// the same, taking the temporary from a copy of a and skipping the work when a[l..r) is already sorted
/* @Verif
requires is_disjoint(tmp, a)
requires 0 <= l && l < r && l <= m && m <= r && r <= len(tmp) && len(tmp) == len(a)
requires is_sorted(a, l, m) && is_sorted(a, m, r)
ensures is_sorted(a, l, r)
ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(old(a), v, l, r)
ensures forall i in 0..<len(a) :: (i < l || r <= i) ==> a[i] == old(a)[i]
*/
merge_using :: proc(tmp, a: []int, l, m, r: int) {
	if l < m && m < r {
		if a[m - 1] <= a[m] {
			// already in order: both sides sorted and the split is a step, so a[l..r) is sorted
		} else {
			blit(tmp, a, l, l, r - l)
			merge(tmp, a, l, m, r)
		}
	}
}

// top-down: sort the two halves, then merge them
/* @Verif
requires is_disjoint(tmp, a)
requires 0 <= l && l <= r && r <= len(a) && len(a) == len(tmp)
decreases r - l
ensures is_sorted(a, l, r)
ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(old(a), v, l, r)
*/
mergesort_rec :: proc(a, tmp: []int, l, r: int) {
	if l >= r - 1 {
		return
	}
	m := l + (r - l) / 2
	mergesort_rec(a, tmp, l, m)
	mergesort_rec(a, tmp, m, r)
	merge_using(tmp, a, l, m, r)
}

/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
top_down_mergesort :: proc(a: []int) {
	tmp := make([]int, len(a))
	copy(tmp, a)
	mergesort_rec(a, tmp, 0, len(a))
}

// bottom-up: merge runs of length len, then double it
/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
bottom_up_mergesort :: proc(a: []int) {
	n := len(a)
	tmp := make([]int, n)
	copy(tmp, a)
	/* @Verif
	invariant 1 <= width
	invariant is_permutation(old(a), a)
	decreases 2 * n - width
	*/
	for width := 1; width < n; width *= 2 {
		round := 0
		/* @Verif
		invariant 0 <= lo && lo == 2 * round * width
		invariant is_permutation(old(a), a)
		decreases n + width - lo
		*/
		for lo := 0; lo < n - width; lo += 2 * width {
			mid := lo + width
			hi := min(n, mid + width)
			merge_using(tmp, a, lo, mid, hi)
			round += 1
		}
	}
}

// the end of the run that starts at lo
/* @Verif
requires 0 <= lo && lo < len(a)
ensures lo < result && result <= len(a)
ensures is_sorted(a, lo, result)
ensures result < len(a) ==> a[result - 1] > a[result]
*/
find_run :: proc(a: []int, lo: int) -> (result: int) {
	i := lo + 1
	/* @Verif
	invariant lo < i && i <= len(a)
	invariant is_sorted(a, lo, i)
	decreases len(a) - i
	*/
	for i < len(a) && a[i - 1] <= a[i] {
		i += 1
	}
	return i
}

// natural mergesort: merge exactly the runs that are already there
/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
natural_mergesort :: proc(a: []int) {
	n := len(a)
	if n <= 1 {
		return
	}
	tmp := make([]int, n)
	copy(tmp, a)
	/* @Verif
	invariant 0 <= first_run && first_run <= n
	invariant is_sorted(a, 0, first_run)
	invariant is_permutation(old(a), a)
	decreases n - first_run
	*/
	for first_run := 0; true; {
		lo := 0
		/* @Verif
		invariant 0 <= lo && lo <= n
		invariant first_run <= n
		invariant lo == 0 || lo >= first_run
		invariant is_permutation(old(a), a)
		decreases n - lo
		*/
		for lo < n - 1 {
			mid := find_run(a, lo)
			if mid == n {
				if lo == 0 {
					return
				}
				break
			}
			hi := find_run(a, mid)
			merge_using(tmp, a, lo, mid, hi)
			if lo == 0 {
				first_run = hi
			}
			lo = hi
		}
		// the outer loop only has to run while the first run keeps growing, which it does above
		if first_run >= n {
			return
		}
	}
}
