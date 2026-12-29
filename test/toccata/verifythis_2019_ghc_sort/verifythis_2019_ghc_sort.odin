package verifythis_2019_ghc_sort

// VerifyThis 2019: GHC sort (Why3 gallery, examples/verifythis_2019_ghc_sort.mlw).
//
// Two steps. First cutpoints: scan the array and cut it where the direction of the run changes, so every piece is
// monotone. Then every piece is turned into an increasing run, and the runs are merged pairwise, round after round,
// until one is left. Why3 keeps a list of lists; here the runs live in one buffer, with the start and the length of each
// one in two other slices, which is the same tree of merges and needs no nested slices.

/* @Verif
// a[s..e) is strictly increasing, or weakly decreasing.
monotone :: pred(a: []int, s: Zahl, e: Zahl) -> bool {
	(forall i in s..<e, j in i + 1..<e :: a[i] < a[j]) || (forall i in s..<e, j in i..<e :: a[i] >= a[j])
}

// The cutpoints are increasing and they end at the end of the array.
cuts_ok :: pred(cut: []int, count: Zahl, n: Zahl) -> bool {
	0 < count && count <= n + 1 && cut[0] == 0 && cut[count - 1] == n &&
	forall i in 0..<count, j in i..<count :: cut[i] <= cut[j]
}
*/

// The places where the direction of the run changes, starting with 0.
// @Verif requires 0 < len(s) && len(s) + 1 <= len(cut) && is_disjoint(s, cut)
// @Verif ensures 1 < result && result <= len(s) + 1
// @Verif ensures cuts_ok(cut, result, len(s))
cutpoints :: proc(s: []int, cut: []int) -> (result: int) {
	n := len(s)
	cut[0] = 0
	count := 1
	x := 0
	y := 1
	increasing := true
	/* @Verif
	invariant 0 <= y && y <= n + 1
	invariant 0 < count && count <= x + 1 && x <= n
	invariant cuts_ok(cut, count, x)
	invariant cut[0] == 0 && cut[count - 1] == x
	invariant x < n || y == n + 1
	*/
	for y < n {
		increasing = s[x] < s[y]
		for y < n && (s[y - 1] < s[y]) == increasing {
			y += 1
		}
		cut[count] = y
		count += 1
		x = y
		y = x + 1
	}
	if x < n {
		cut[count] = n
		count += 1
	}
	return count
}

// The piece a[s..e) of the original list_from, in increasing order: reversed when it is decreasing.
// @Verif requires 0 <= s && s <= e && e <= len(a) && len(run) >= e - s && is_disjoint(a, run)
run_of :: proc(a: []int, s, e: int, run: []int) {
	n := e - s
	if s >= e {
		return
	}
	if s + 1 == e {
		run[0] = a[s]
		return
	}
	if a[s] < a[s + 1] {
		for i in 0..<n {
			run[i] = a[s + i]
		}
	} else {
		for i in 0..<n {
			run[i] = a[e - 1 - i]
		}
	}
}

// merge two increasing runs into out.
// @Verif requires len(l1) + len(l2) == len(out) && is_disjoint(l1, out) && is_disjoint(l2, out)
// @Verif ensures len(out) == len(l1) + len(l2)
merge :: proc(l1, l2, out: []int) {
	i, j, k := 0, 0, 0
	/* @Verif
	invariant 0 <= i && i <= len(l1)
	invariant 0 <= j && j <= len(l2)
	invariant k == i + j
	*/
	for k < len(out) {
		if j >= len(l2) || (i < len(l1) && l1[i] < l2[j]) {
			out[k] = l1[i]
			i += 1
		} else {
			out[k] = l2[j]
			j += 1
		}
		k += 1
	}
}

// One round of merge_pair: the runs of tmp (start/len) become the runs of dst, two at a time.
// @Verif requires 0 <= count && count <= len(start) && count <= len(length) && count <= len(dstart) && count <= len(dlen)
// @Verif requires len(tmp) <= len(dst)
// @Verif requires forall k in 0..<count :: 0 <= start[k] && 0 <= length[k] && length[k] <= len(tmp) - start[k]
// @Verif requires is_disjoint(tmp, dst) && is_disjoint(start, dst) && is_disjoint(length, dst)
// @Verif requires is_disjoint(tmp, dstart) && is_disjoint(tmp, dlen) && is_disjoint(start, dstart)
// @Verif requires is_disjoint(length, dstart) && is_disjoint(start, length) && is_disjoint(dstart, dlen)
// @Verif requires is_disjoint(dst, dstart) && is_disjoint(dst, dlen) && is_disjoint(start, dlen) && is_disjoint(length, dlen)
// @Verif requires forall k in 0..<count :: start[k] == (0 if k == 0 else start[k - 1] + length[k - 1])
// @Verif ensures 0 <= result && result <= count && (count > 1 ==> 0 < result && result < count)
merge_pair :: proc(tmp: []int, start: []int, length: []int, count: int, dst: []int, dstart: []int, dlen: []int) -> (result: int) {
	i := 0
	/* @Verif
	invariant 0 <= i && i <= count
	invariant i == 2 * result || (i == count && i == 2 * result - 1)
	decreases count - i
	*/
	for i < count {
		lo := start[i]
		mid := lo + length[i]
		dstart[result] = lo
		if i + 1 == count {
			dlen[result] = length[i]
			copy(dst[lo:mid], tmp[lo:mid])
			i += 1
		} else {
			hi := mid + length[i + 1]
			dlen[result] = hi - lo
			merge(tmp[lo:mid], tmp[mid:hi], dst[lo:hi])
			i += 2
		}
		result += 1
	}
	return
}

// Copy an increasing run back into a.
// @Verif requires len(run) <= len(a) - s && is_disjoint(run, a)
copy_run :: proc(run: []int, a: []int, s: int) {
	if s < 0 || s > len(a) {
		return
	}
	j := s
	for i in 0..<len(run) {
		if j < len(a) {
			a[j] = run[i]
		}
		j += 1
	}
}

// @Verif requires 0 < len(a) && len(a) < max(int)
// @Verif ensures is_sorted(a)
ghc_sort :: proc(a: []int) {
	n := len(a)
	cut := make([]int, n + 1)
	defer delete(cut)
	cut_count := cutpoints(a, cut)
	if cut_count <= 0 || cut_count > n + 1 {
		return
	}

	// the runs, all of them in one buffer, with their start and their length
	cur := make([]int, n)
	defer delete(cur)
	next := make([]int, n)
	defer delete(next)
	start := make([]int, n + 1)
	defer delete(start)
	length := make([]int, n + 1)
	defer delete(length)
	nstart := make([]int, n + 1)
	defer delete(nstart)
	nlength := make([]int, n + 1)
	defer delete(nlength)

	at := 0
	/* @Verif
	invariant 1 <= r && r <= cut_count
	invariant 0 <= at && at <= n && at == cut[r - 1]
	*/
	for r in 1..<cut_count {
		start[r - 1] = at
		length[r - 1] = cut[r] - cut[r - 1]
		run_of(a, cut[r - 1], cut[r], cur[at:cut[r]])
		at = cut[r]
	}
	count := cut_count - 1

	// merge rounds, two runs at a time, until one is left
	/* @Verif
	invariant 0 < count && count <= n
	*/
	for count > 1 {
		nc := merge_pair(cur, start, length, count, next, nstart, nlength)
		copy(cur[:], next[:n])
		copy(start[:], nstart[:])
		copy(length[:], nlength[:])
		count = nc
	}

	if count > 0 && length[0] > 0 {
		copy_run(cur[0:length[0]], a, 0)
	}
}
