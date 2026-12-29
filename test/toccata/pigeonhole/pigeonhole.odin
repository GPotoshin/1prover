package pigeonhole

// The pigeonhole principle: n values, fewer than n places, so two of them are the same.
//
// Why3 proves it with a ghost set of the values seen so far and ends in `absurd`, because walking all n values without
// meeting a repeat would put n of them into m < n places. Odin has no ghost set and no absurd, so the same walk keeps the
// values it has seen in a slice of booleans and hands back the two positions it found. The clauses are the original's.

/* @Verif
// The set Why3 builds with the ghost function `below n`: everything from 0 to n - 1.
below :: pred(x: Zahl, n: Zahl) -> bool { 0 <= x && x < n }

// The values are all in the places there are: Why3's `forall i. 0 <= i < n -> 0 <= f i < m`.
inside :: pred(f: []int, m: Zahl) -> bool { forall k in 0..<len(f) :: 0 <= f[k] && f[k] < m }
count_bound :: lemma(a: []bool, n: Zahl) {
	requires 0 <= n && n <= len(a)
	ensures count_equal(a, true, 0, n) <= n
	decreases n
}
empty_seen :: lemma(a: []bool, n: Zahl) {
	requires 0 <= n && n <= len(a)
	requires forall i in 0..<n :: !a[i]
	ensures count_equal(a, true, 0, n) == 0
	decreases n
}
*/

/* @Verif
requires 0 <= m && m < n && n == len(f)
requires inside(f, m)
ensures 0 <= i1 && i1 < i2 && i2 < n
ensures f[i1] == f[i2]
*/
pigeonhole :: proc(n, m: int, f: []int) -> (i1, i2: int) {
	seen := make([]bool, m)
	defer delete(seen)
	// @Verif use empty_seen(seen, m)
	/* @Verif
	invariant 0 <= i && i <= m
	invariant i == count_equal(seen, true, 0, m)
	invariant forall x in 0..<m :: seen[x] == (exists j in 0..<i :: f[j] == x)
	*/
	for i in 0..<n {
		if seen[f[i]] {
			// The first one that had this value is the other one.
			// @Verif invariant forall k in 0..<j :: f[k] != f[i]
			for j in 0..<i {
				if f[j] == f[i] {
					return j, i
				}
			}
			return -1, -1
		}
		seen[f[i]] = true
		// @Verif use count_bound(seen, m)
	}
	return -1, -1
}
