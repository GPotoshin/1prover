package verifythis_2015_relaxed_prefix

// VerifyThis 2015, problem 1 (Why3 gallery, examples/verifythis_2015_relaxed_prefix.mlw): is `pat` a relaxed prefix of `a`,
// that is, is it a prefix of `a` after removing at most one element from `pat`?
//
// The Java reference implementation walks `pat` with a `shift` that becomes 1 at the first mismatch, and gives up at the
// second. The Why3 version adds the ghost `ignored`, the index that was skipped. Its `type char` with an abstract `eq` is a
// plain `int` here, so `eq pat[i] a[j]` is `pat[i] == a[j]`.

/* @Verif
// `eq_array a1 ofs1 a2 ofs2 len`: the two slices agree on len elements from the given offsets
eq_array :: pred(a1: []int, ofs1: int, a2: []int, ofs2: int, len: int) -> bool {
	0 <= len && 0 <= ofs1 && 0 <= ofs2 && ofs1 + len <= len(a1) && ofs2 + len <= len(a2) &&
	forall i in 0..<len :: a1[ofs1 + i] == a2[ofs2 + i]
}

// `pat` is a prefix of `a`, or it becomes one by dropping one of its elements
is_relaxed_prefix :: pred(pat, a: []int) -> bool {
	n := len(pat)
	eq_array(pat, 0, a, 0, n) ||
	(exists i: int :: 0 <= i && i < n &&
		eq_array(pat, 0, a, 0, i) &&
		eq_array(pat, i + 1, a, i, n - i - 1))
}
*/

// @Verif requires is_disjoint(pat, a)
// @Verif ensures result == is_relaxed_prefix(pat, a)
is_relaxed_prefix :: proc(pat, a: []int) -> bool {
	n := len(pat)
	m := len(a)
	shift := 0
	ignored := 0
	/* @Verif
	invariant 0 <= shift && shift <= 1
	invariant shift == 1 ==> (0 <= ignored && ignored < i)
	invariant m + shift >= i
	invariant shift == 0 ==> eq_array(pat, 0, a, 0, i)
	invariant shift == 1 ==> (eq_array(pat, 0, a, 0, ignored) &&
	                          eq_array(pat, ignored + 1, a, ignored, i - ignored - 1) &&
	                          !eq_array(pat, 0, a, 0, i) &&
	                          (ignored < m ==> pat[ignored] != a[ignored]))
	decreases n - i
	*/
	for i in 0 ..< n {
		if i - shift >= m || pat[i] != a[i - shift] {
			if shift == 1 {
				return false
			}
			ignored = i
			shift = 1
		}
	}
	return true
}
