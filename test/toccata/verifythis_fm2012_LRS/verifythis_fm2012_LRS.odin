package verifythis_fm2012_LRS

/*
Longest repeated substring through a suffix array, from the Toccata gallery (Why3), VerifyThis FM 2012, 90 minutes:
`verifythis_fm2012_LRS.mlw`, modules LCP, SuffixSort, SuffixArray and LRS.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_LRS.en.html

The text is an array of integers. `lcp a x y` is the length of the longest common prefix of the suffixes starting at x
and at y; a suffix array is the array of the starting indices 0, 1, ..., n - 1 sorted by that comparison; and the longest
repeated substring is the longest common prefix of two neighbouring suffixes of the suffix array.

Why3 writes the pieces as modules with `use LCP`, and its `suffixArray` is a record with an invariant. Odin has one
namespace and no record invariants, so the suffix array is a plain slice here and the invariant `range_data` is a
`requires` of every procedure that needs it. The two global `ref`s that the Why3 `lrs` writes are its results.
*/

/* @Verif
// The l characters from x are the l characters from y.
is_common_prefix :: pred(a: []int, x, y, l: Zahl) -> bool {
	0 <= l && x + l <= len(a) && y + l <= len(a) &&
	forall i in 0..<l :: a[x + i] == a[y + i]
}

// l is the longest such: no longer one is common to both suffixes.
is_longest_common_prefix :: pred(a: []int, x, y, l: Zahl) -> bool {
	is_common_prefix(a, x, y, l) &&
	forall m in l + 1..<len(a) + 1 :: !is_common_prefix(a, x, y, m)
}

// The suffix at x comes before the suffix at y.
lt :: pred(a: []int, x, y: Zahl) -> bool {
	0 <= x && x <= len(a) && 0 <= y && y <= len(a) &&
	(exists l in 0..<len(a) + 1 ::
		is_common_prefix(a, x, y, l) && y + l < len(a) && (x + l == len(a) || a[x + l] < a[y + l]))
}

// Before, or the same suffix.
le :: pred(a: []int, x, y: Zahl) -> bool { x == y || lt(a, x, y) }

// The entries data[lo] to data[hi - 1] are in order.
sorted_sub :: pred(a: []int, data: []int, lo, hi: Zahl) -> bool {
	forall i1 in lo..<hi, i2 in i1..<hi :: le(a, data[i1], data[i2])
}

// The whole suffix array is in order.
sorted :: pred(a: []int, data: []int) -> bool { sorted_sub(a, data, 0, len(data)) }

// data holds each of 0, ..., n - 1 once: Why3's `range data` (map.MapInjection.range).
range_data :: pred(data: []int, n: Zahl) -> bool {
	len(data) == n && (forall i in 0..<n :: 0 <= data[i] && data[i] < n) &&
	(forall i in 0..<n, j in 0..<i :: data[i] != data[j])
}
*/

/* @Verif
// Why3's `lemma not_common_prefix_if_last_char_are_different`.
diff_char :: lemma(a: []int, x, y, l: Zahl) {
	requires 0 <= l && x + l < len(a) && y + l < len(a) && a[x + l] != a[y + l]
	ensures !is_common_prefix(a, x, y, l + 1)
}

// Why3's `lemma longest_common_prefix_succ`.
lcp_succ :: lemma(a: []int, x, y, l: Zahl) {
	requires is_common_prefix(a, x, y, l) && !is_common_prefix(a, x, y, l + 1)
	ensures is_longest_common_prefix(a, x, y, l)
}
*/

/* @Verif
requires 0 <= x && x <= len(a)
requires 0 <= y && y <= len(a)
ensures is_longest_common_prefix(a, x, y, result)
ensures x + result < len(a) && y + result < len(a) ==> a[x + result] != a[y + result]
*/
lcp :: proc(a: []int, x, y: int) -> int {
	n := len(a)
	l := 0
	/* @Verif
	invariant is_common_prefix(a, x, y, l)
	decreases n - l
	*/
	for x + l < n && y + l < n && a[x + l] == a[y + l] {
		l += 1
	}
	return l
}

/* @Verif
requires 0 <= x && x <= len(a)
requires 0 <= y && y <= len(a)
ensures result == 0 ==> x == y
ensures result < 0 ==> lt(a, x, y)
ensures result > 0 ==> lt(a, y, x)
*/
compare :: proc(a: []int, x, y: int) -> int {
	if x == y {
		return 0
	}
	n := len(a)
	l := lcp(a, x, y)
	// @Verif assert is_common_prefix(a, y, x, l)
	// @Verif assert 0 <= l && l <= n
	if x + l == n {
		return -1
	}
	if y + l == n {
		return 1
	}
	if a[x + l] < a[y + l] {
		return -1
	}
	if a[x + l] > a[y + l] {
		return 1
	}
	// Why3 ends with `absurd` here: the two characters differ, so this is never reached.
	return 0
}

/* @Verif
// Why3's `let sort (a) (data)`: insertion sort of the suffix array, comparing the suffixes.
requires len(data) == len(a)
requires range_data(data, len(a))
requires is_disjoint(a, data)
ensures sorted(a, data)
ensures range_data(data, len(a))
ensures is_permutation(old(data), data)
*/
sort :: proc(a: []int, data: []int) {
	n := len(data)
	/* @Verif
	invariant is_permutation(old(data), data)
	invariant sorted_sub(a, data, 0, i)
	invariant range_data(data, n)
	*/
	for i in 0..<n {
		j := i
		/* @Verif
		invariant 0 <= j && j <= i
		invariant range_data(data, n)
		invariant is_permutation(old(data), data)
		invariant sorted_sub(a, data, 0, j)
		invariant sorted_sub(a, data, j, i + 1)
		invariant forall k1 in 0..<j, k2 in j + 1..<i + 1 :: le(a, data[k1], data[k2])
		decreases j
		*/
		for j > 0 && compare(a, data[j - 1], data[j]) > 0 {
			data[j], data[j - 1] = data[j - 1], data[j]
			j -= 1
		}
	}
}

/* @Verif
// Why3's SuffixArray.select.
requires 0 <= i && i < len(suffixes)
ensures result == suffixes[i]
*/
select :: proc(suffixes: []int, i: int) -> int {
	return suffixes[i]
}

/* @Verif
// Why3's SuffixArray.create: the indices sorted by their suffix.
requires len(suf) == len(a) && is_disjoint(a, suf)
requires 0 < len(a)
ensures sorted(a, suf)
ensures range_data(suf, len(a))
*/
create :: proc(a: []int, suf: []int) {
	n := len(a)
	/* @Verif
	invariant forall j in 0..<i :: suf[j] == j
	*/
	for i in 0..<n {
		suf[i] = i
	}
	sort(a, suf)
}

/* @Verif
// Why3's SuffixArray.lcp: the lcp of the suffix i - 1 and the suffix i of the suffix array.
requires 0 < i && i < len(suffixes)
requires len(values) == len(suffixes)
// The suffix array's own invariant, which Why3's record carries: the entries are the indices of the text.
requires range_data(suffixes, len(values))
ensures is_longest_common_prefix(values, suffixes[i], suffixes[i - 1], result)
ensures suffixes[i] + result < len(values) && suffixes[i - 1] + result < len(values) ==> values[suffixes[i] + result] != values[suffixes[i - 1] + result]
*/
lcp_of :: proc(values: []int, suffixes: []int, i: int) -> int {
	return lcp(values, suffixes[i], suffixes[i - 1])
}

/* @Verif
// Why3's LRS.lrs, which writes its three globals.
requires 0 < len(a) && len(suf) == len(a)
requires sorted(a, suf) && range_data(suf, len(a))
ensures 0 <= length && length <= len(a)
ensures 0 <= start && start <= len(a)
ensures 0 <= start2 && start2 <= len(a)
ensures is_longest_common_prefix(a, start, start2, length)
*/
lrs :: proc(a: []int, suf: []int) -> (start: int, start2: int, length: int) {
	n := len(a)
	start = 0
	length = 0
	start2 = n
	c := 0
	/* @Verif
	invariant 0 <= start && start <= n && 0 <= start2 && start2 <= n
	invariant is_common_prefix(a, start, start2, length)
	invariant start + length < n && start2 + length < n ==> a[start + length] != a[start2 + length]
	invariant 0 <= length && length <= len(a)
	invariant 0 <= i && i <= n
	decreases n - i
	*/
	for i in 1..<n {
		c = lcp_of(a, suf, i)
		if c > length {
			start = select(suf, i)
			start2 = select(suf, i - 1)
			length = c
		}
	}
	// @Verif use diff_char(a, start, start2, length)
	// @Verif use lcp_succ(a, start, start2, length)
	return start, start2, length
}
