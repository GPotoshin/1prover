package algo63

import "core:math/rand"

/*
Algorithm 63 by C. A. R. Hoare, Communications of the ACM, volume 4, issue 7 (July 1961), pages 321-322.
Partition a[m..n] around a pivot x = a[f] with a random f in [m, n]: afterwards nothing before i is
greater than anything after j, so everything between j and i equals the pivot. From the Toccata gallery,
algo63; Why3 source examples/algo63.mlw (module Algo63).
*/

// Swap a[i] and a[j]. The Why3 original also takes ghost m, n to state permut_sub over [m, n]; that
// follows from the swap itself, so the ghost arguments are left out and the body is read directly.
exchange :: proc(a: []int, i, j: int) {
	a[i], a[j] = a[j], a[i]
}

// A random index in [m, n], like the val random of the Why3 source. The requires says what the
// implementation needs: m <= n so that the range is not empty, and n < max(int) so that n + 1 does
// not overflow (at n = max(int) the old contract was wrong, odin-prover found the counterexample).
/* @Verif
requires m <= n && n < max(int)
ensures m <= result && result <= n
*/
random :: proc(m, n: int) -> int {
	return rand.int_range(m, n + 1)
}

// Partition a[m..n] around the pivot x = a[f]. The Why3 source splits this into partition_ (the pivot
// as a ghost ref, i and j as refs, a recursive up_down) and partition (which hides the ghost); Odin has
// no ghost refs, so one procedure with named results does both, and the recursion of up_down is the
// for loop with break, which is the same iteration. The last ensures says the same as the Why3
// postcondition exists x :: (everything up to j <= x) && (everything between j and i == x) &&
// (everything from i >= x): with m <= j < i <= n, nothing before i being greater than nothing after j
// forces the middle to one value and bounds it by the two outer parts.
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
