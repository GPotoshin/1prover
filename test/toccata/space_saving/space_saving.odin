package space_saving

// The Space-Saving algorithm (Why3 gallery, examples/space_saving.mlw). A stream of values is read once; k counters stand
// for the values seen most often, and a value that is not among them takes the place of the smallest counter, which grows by
// one. The original reads an infinite stream (`diverges`); here the stream is a slice, which is the same loop over fewer
// values.

/* @Verif
occurs :: pred(v: int, a: []int, n: int) -> bool { exists i in 0..<n :: a[i] == v }
*/

// The position of a minimum of a, the `minimum` of the original.
/* @Verif
requires len(a) > 0 && len(a) <= 1_000_000
ensures 0 <= result && result < len(a)
ensures forall i in 0..<len(a) :: a[result] <= a[i]
*/
minimum :: proc(a: []int) -> int {
	m := 0
	/* @Verif
	invariant 0 <= m && m < len(a)
	invariant forall j in 0..<i :: a[m] <= a[j]
	*/
	for i := 1; i < len(a); i += 1 {
		if a[i] < a[m] do m = i
	}
	return m
}

// The `find` of the original: where x stands in e, or k when it is not there.
/* @Verif
requires len(e) == k && 0 <= k
ensures 0 <= result && result <= k
ensures forall j in 0..<result :: e[j] != x
ensures result < k ==> e[result] == x
*/
find :: proc(k: int, x: int, e: []int) -> int {
	/* @Verif
	invariant forall j in 0..<i :: e[j] != x
	*/
	for i := 0; i < k; i += 1 {
		if e[i] == x do return i
	}
	return k
}

// The k counters, updated with one value: the `increment` of the original.
/* @Verif
requires 0 <= i && i < len(c)
ensures c[i] == old(c[i]) + 1
ensures forall j in 0..<len(c) :: j != i ==> c[j] == old(c[j])
*/
increment :: proc(c: []int, i: int) {
	c[i] += 1
}

// The whole algorithm over a finite stream: k values, and how often each was counted. Any value that occurs more than n/k
// times is among them, which is what the original's `[@expl:thm]` says.
/* @Verif
requires k >= 2 && k <= 1_000_000 && len(s) <= 1_000_000_000
ensures len(e) == k && len(c) == k
ensures forall i in 0..<k :: c[i] >= 0
ensures forall y: int :: k * count_equal(s, y, 0, len(s)) > len(s) ==> (exists i in 0..<k :: e[i] == y)
*/
space_saving :: proc(s: []int, k: int) -> (e: []int, c: []int) {
	n := len(s)
	e = make([]int, k)
	c = make([]int, k)
	// the original starts from an empty stream, so with values not among the counters yet; a value outside the stream can
	// only be a filler, and 0 stands for the `dummy` of the original
	/* @Verif
	invariant forall i in 0..<k :: c[i] >= 0
	*/
	for i := 0; i < n; i += 1 {
		x := s[i]
		j := find(k, x, e)
		if j < k {
			increment(c, j)
		} else {
			m := minimum(c)
			e[m] = x
			increment(c, m)
		}
	}
	return
}
