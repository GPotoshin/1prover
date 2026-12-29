package mergesort_array

/*
Mergesort over arrays, Why3 gallery entry `mergesort_array`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_array.en.html).

The Why3 file is four modules: Merge (merge and merge_using), TopDownMergesort, BottomUpMergesort and
NaturalMergesort. All four are here, in the same order.

Why3's `elt` with an abstract `le` is `int` with `<=`; `sorted_sub a lo hi` is `is_sorted(a, lo, hi)`;
`permut`/`permut_all`/`permut_sub` are `is_permutation`; and the multiset count `occ v a lo hi` is
`count_equal(a, v, lo, hi)`.

Labels name intermediate arrays. The merge contracts record counts over the changed range
and equality outside it, which together prove that the entire array is a permutation.
*/

// copy dst[dst_off..] from src[src_off..], n elements: Why3's `blit`
/* @Verif
requires is_disjoint(dst, src)
requires 0 <= dst_off && dst_off <= len(dst) && 0 <= src_off && src_off <= len(src)
requires 0 <= n && n <= len(dst) - dst_off && n <= len(src) - src_off
ensures forall i in 0..<n :: dst[dst_off + i] == src[src_off + i]
ensures dst_off == src_off ==> forall i in dst_off..<dst_off + n :: dst[i] == src[i]
ensures forall i in 0..<len(dst) :: (i < dst_off || dst_off + n <= i) ==> dst[i] == old(dst)[i]
*/
blit :: proc(dst, src: []int, dst_off, src_off, n: int) {
	for i in 0..<n {
		dst[dst_off + i] = src[src_off + i]
	}
}

/* @Verif
split_counts :: lemma(a: []int, l, m, r: Zahl) {
	requires 0 <= l && l <= m && m <= r && r <= len(a)
	decreases r - m
	ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(a, v, l, m) + count_equal(a, v, m, r)
}
same_counts :: lemma(a, b: []int, l, r: Zahl) {
	requires 0 <= l && l <= r && r <= len(a) && r <= len(b)
	requires forall i in l..<r :: a[i] == b[i]
	decreases r - l
	ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(b, v, l, r)
}
*/

/* @Verif
whole_permutation :: lemma(a, b: []int, l, r: Zahl) {
	requires len(a) == len(b) && 0 <= l && l <= r && r <= len(a)
	requires forall i in 0..<len(a) :: (i < l || r <= i) ==> a[i] == b[i]
	requires forall v: Zahl :: count_equal(a, v, l, r) == count_equal(b, v, l, r)
	use same_counts(a, b, 0, l)
	use same_counts(a, b, r, len(a))
	use split_counts(a, 0, l, r)
	use split_counts(b, 0, l, r)
	use split_counts(a, 0, r, len(a))
	use split_counts(b, 0, r, len(a))
	assert forall v: Zahl :: count_equal(a, v, 0, len(a)) == count_equal(b, v, 0, len(a))
	ensures is_permutation(a, b)
}
*/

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
	invariant i - l == (k - l) - (j - m)
	invariant forall v: Zahl :: count_equal(a, v, l, k) == count_equal(tmp, v, l, i) + count_equal(tmp, v, m, j)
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
ensures is_permutation(old(a), a)
ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(old(a), v, l, r)
ensures forall i in 0..<len(a) :: (i < l || r <= i) ==> a[i] == old(a)[i]
*/
merge_using :: proc(tmp, a: []int, l, m, r: int) {
	if l < m && m < r {
		if a[m - 1] <= a[m] {
			// already in order: both sides sorted and the split is a step, so a[l..r) is sorted
		} else {
			blit(tmp, a, l, l, r - l)
			// @Verif assert forall k in l..<r :: tmp[k] == a[k]
			// @Verif use same_counts(tmp, a, l, r)
			// @Verif use split_counts(tmp, l, m, r)
			merge(tmp, a, l, m, r)
			// @Verif use whole_permutation(old(a), a, l, r)
		}
	}
}

// top-down: sort the two halves, then merge them
/* @Verif
requires is_disjoint(tmp, a)
requires 0 <= l && l <= r && r <= len(a) && len(a) == len(tmp)
decreases r - l
ensures is_sorted(a, l, r)
ensures is_permutation(old(a), a)
ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(old(a), v, l, r)
ensures forall i in 0..<len(a) :: (i < l || r <= i) ==> a[i] == old(a)[i]
*/
mergesort_rec :: proc(a, tmp: []int, l, r: int) {
	if l >= r - 1 {
		return
	}
	m := l + (r - l) / 2
	// @Verif use split_counts(a, l, m, r)
	mergesort_rec(a, tmp, l, m)
	// @Verif use same_counts(a, old(a), m, r)
	// @Verif label Half
	mergesort_rec(a, tmp, m, r)
	// @Verif use same_counts(a, at(a, Half), l, m)
	// @Verif use split_counts(a, l, m, r)
	merge_using(tmp, a, l, m, r)
}

/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
top_down_mergesort :: proc(a: []int) {
	tmp := make([]int, len(a))
	defer delete(tmp)
	mergesort_rec(a, tmp, 0, len(a))
}

// A prefix or suffix of sorted runs. Only the last run of the array may be short.
/* @Verif
runs :: pred(a: []int, lo, hi, width: Zahl) -> bool {
	decreases hi - lo
	lo == hi || (lo < hi && width > 0 && (lo + width <= hi || hi == len(a)) &&
		is_sorted(a, lo, min(hi, lo + width)) && runs(a, min(hi, lo + width), hi, width))
}
singletons :: lemma(a: []int, lo: Zahl) {
	requires 0 <= lo && lo <= len(a)
	decreases len(a) - lo
	ensures runs(a, lo, len(a), 1)
}
preserve_runs :: lemma(a, b: []int, lo, hi, width: Zahl) {
	requires len(a) == len(b) && 0 <= lo && lo <= hi && hi <= len(a) && 0 < width
	requires runs(a, lo, hi, width)
	requires forall i in lo..<hi :: a[i] == b[i]
	decreases hi - lo
	ensures runs(b, lo, hi, width)
}
add_run :: lemma(a: []int, lo, mid, hi, width: Zahl) {
	requires 0 <= lo && lo <= mid && mid < hi && hi <= len(a) && width > 0
	requires runs(a, lo, mid, width) && is_sorted(a, mid, hi)
	requires hi == min(len(a), mid + width)
	decreases mid - lo
	ensures runs(a, lo, hi, width)
}
*/

// Merge adjacent runs, doubling their width without overflowing on the last pass.
/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
bottom_up_mergesort :: proc(a: []int) {
	n := len(a)
	tmp := make([]int, n)
	defer delete(tmp)
	// @Verif use singletons(a, 0)
	/* @Verif
	invariant 1 <= width
	invariant runs(a, 0, n, width)
	invariant is_permutation(old(a), a)
	decreases n - width
	*/
	for width := 1; width < n; {
		next := width + min(width, n - width)
		lo := 0
		/* @Verif
		invariant 0 <= lo && lo <= n
		invariant runs(a, 0, lo, next)
		invariant runs(a, lo, n, width)
		invariant is_permutation(old(a), a)
		decreases n - lo
		*/
		for lo < n {
			mid := lo + min(width, n - lo)
			hi := mid + min(width, n - mid)
			// @Verif assert runs(a, mid, n, width)
			// @Verif assert runs(a, hi, n, width)
			// @Verif label Before
			merge_using(tmp, a, lo, mid, hi)
			// @Verif use preserve_runs(at(a, Before), a, 0, lo, next)
			// @Verif use preserve_runs(at(a, Before), a, hi, n, width)
			// @Verif use add_run(a, 0, lo, hi, next)
			lo = hi
		}
		width = next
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
	defer delete(tmp)
	/* @Verif
	invariant 0 <= first_run && first_run <= n
	invariant is_sorted(a, 0, first_run)
	invariant is_permutation(old(a), a)
	decreases n - first_run
	*/
	for first_run := 0; true; {
		// @Verif label Pass
		lo := 0
		/* @Verif
		invariant 0 <= lo && lo <= n
		invariant 0 <= first_run && first_run <= n
		invariant is_sorted(a, 0, first_run)
		invariant lo == 0 ==> first_run == at(first_run, Pass)
		invariant lo > 0 ==> first_run > at(first_run, Pass)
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
