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
	(forall i in s..<e, j in i..<e :: a[i] < a[j]) || (forall i in s..<e, j in i..<e :: a[i] >= a[j])
}

// The cutpoints are increasing and they end at the end of the array.
cuts_ok :: pred(cut: []int, count: Zahl, n: Zahl) -> bool {
	0 < count && count <= n + 1 && cut[0] == 0 && cut[count - 1] == n &&
	forall i in 0..<count, j in i..<count :: cut[i] <= cut[j]
}
*/

// The places where the direction of the run changes, starting with 0.
// @Verif requires 0 < len(s) && len(s) + 1 <= len(cut) && is_disjoint(s, cut)
// @Verif ensures 0 < result && result <= len(s) + 1
cutpoints :: proc(s: []int, cut: []int) -> (result: int) {
	n := len(s)
	cut[0] = 0
	count := 1
	x := 0
	y := 1
	increasing := true
	/* @Verif
	invariant 0 <= y && y <= n + 1
	invariant 0 < count && count <= n + 1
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
// @Verif requires len(l1) + len(l2) == len(out) && is_disjoint(l1, out) && is_disjoint(l2, out) && is_disjoint(l1, l2)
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
// @Verif requires forall k in 0..<count :: 0 <= start[k] && 0 <= length[k] && start[k] + length[k] <= len(tmp)
// @Verif requires is_disjoint(tmp, dst) && is_disjoint(start, dst) && is_disjoint(length, dst)
// @Verif requires is_disjoint(tmp, dstart) && is_disjoint(tmp, dlen) && is_disjoint(start, dstart)
// @Verif requires is_disjoint(length, dstart) && is_disjoint(start, length) && is_disjoint(dstart, dlen)
merge_pair :: proc(tmp: []int, start: []int, length: []int, count: int, dst: []int, dstart: []int, dlen: []int) -> (result: int) {
	scratch := make([]int, len(tmp))
	defer delete(scratch)
	out := 0
	dst_at := 0
	i := 0
	/* @Verif
	invariant 0 <= i && i <= count
	invariant 0 <= result && result <= count
	*/
	for i < count {
		if i + 1 >= count {
			dstart[result] = dst_at
			dlen[result] = length[i]
			for x in 0..<length[i] {
				dst[dst_at + x] = tmp[start[i] + x]
			}
			dst_at += length[i]
			result += 1
			i += 1
		} else {
			// the same merge as above, written out because odin-prover cannot see that two parts of one buffer are disjoint
			n1 := length[i]
			n2 := length[i + 1]
			a1 := 0
			a2 := 0
			k := 0
			for k < n1 + n2 {
				if a2 >= n2 || (a1 < n1 && tmp[start[i] + a1] < tmp[start[i + 1] + a2]) {
					scratch[k] = tmp[start[i] + a1]
					a1 += 1
				} else {
					scratch[k] = tmp[start[i + 1] + a2]
					a2 += 1
				}
				k += 1
			}
			dstart[result] = dst_at
			dlen[result] = length[i] + length[i + 1]
			for x in 0..<length[i] + length[i + 1] {
				dst[dst_at + x] = scratch[x]
			}
			dst_at += length[i] + length[i + 1]
			result += 1
			i += 2
		}
	}
	_ = out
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

// @Verif requires 0 < len(a)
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
	invariant 0 <= at && at <= n
	*/
	for r in 1..<cut_count {
		start[r - 1] = at
		length[r - 1] = cut[r] - cut[r - 1]
		run_of(a, cut[r - 1], cut[r], cur[at:at + cut[r] - cut[r - 1]])
		at += cut[r] - cut[r - 1]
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
