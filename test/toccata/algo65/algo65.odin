package algo65

import "core:math/rand"

/*
Algorithm 65 (fixed version) by C. A. R. Hoare, Communications of the ACM, volume 4, issue 7 (July 1961),
pages 321-322: find. After find(a, m, n, k), a[k] holds the element that would stand at k if a[m..n] was
sorted. From the Toccata gallery, algo65; Why3 source examples/algo65.mlw (module Algo65). The Why3 source
takes partition as a val with its contract; here the partition of algorithm 63 stands in for it, with the
same contract.
*/

// Swap a[i] and a[j]. The Why3 original also takes ghost m, n to state permut_sub over [m, n]; that
// follows from the swap itself, so the ghost arguments are left out and the body is read directly.
exchange :: proc(a: []int, i, j: int) {
	a[i], a[j] = a[j], a[i]
}

// A random index in [m, n], like the val random of algorithm 63. The requires says what the
// implementation needs: m <= n so that the range is not empty, and n < max(int) so that n + 1 does
// not overflow (at n = max(int) the old contract was wrong, odin-prover found the counterexample).
/* @Verif
requires m <= n && n < max(int)
ensures m <= result && result <= n
*/
random :: proc(m, n: int) -> int {
	return rand.int_range(m, n + 1)
}

// Partition a[m..n] around the pivot x = a[f]; the same procedure and contract as in algo63. The last
// ensures says the same as the Why3 postcondition exists x :: (everything up to j <= x) && (everything
// between j and i == x) && (everything from i >= x).
/* @Verif
requires 0 <= m && m < n && n < len(a)
ensures m <= j && j < i && i <= n
ensures is_permutation(old(a), a, m, n + 1)
ensures forall r in m..<i, s in j + 1..=n :: a[r] <= a[s]
*/
partition :: proc(a: []int, m, n: int) -> (i, j: int) {
	f := random(m, n)
	x := a[f]
	i, j = m, n
	for {
		for i < n && a[i] <= x do i += 1
		for m < j && a[j] >= x do j -= 1
		if i >= j do break
		exchange(a, i, j)
		i += 1
		j -= 1
	}
	// Put the pivot into the middle: the scans only swap elements > x with elements < x, so a[f] still
	// holds x and f lies outside the middle.
	if i < f {
		exchange(a, i, f)
		i += 1
	} else if f < j {
		exchange(a, f, j)
		j -= 1
	}
	return
}

// Find: bring into a[k] the element that would stand at k if a[m..n] was sorted, by partitioning and
// continuing in the one part that contains k (at most one of the two calls runs, since j < i). The Why3
// variant is n - m, which both calls make smaller (j < n and m < i), so no decreases clause is written.
/* @Verif
requires 0 <= m && m <= k && k <= n && n < len(a)
ensures is_permutation(old(a), a, m, n + 1)
ensures forall r in m..=k :: a[r] <= a[k]
ensures forall r in k..=n :: a[k] <= a[r]
*/
find :: proc(a: []int, m, n, k: int) {
	if m >= n do return
	i, j := partition(a, m, n)
	if k <= j do find(a, m, j, k)
	if i <= k do find(a, i, n, k)
}
