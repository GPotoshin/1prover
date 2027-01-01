package sumrange

// Range sum queries (Why3 gallery, examples/sumrange.mlw).
//
// The specification is the function sum a i j = a[i] + ... + a[j-1], with its axioms; the port writes it as the recursion
// the axioms describe. Then the two algorithms of the file that need no tree: the linear query, and the cumulative array
// that answers in constant time and updates in linear time.
//
// The third part of the Why3 file, a cumulative tree of (low, high, isum) nodes with a query and an update in logarithmic
// time, is left out: it is a recursive variant type with a ghost array and updates of the form 'a[i <- v]'.

/* @Verif
sum :: func(a: []int, i, j: Zahl) -> Zahl {
	decreases j - i
	0 if j <= i else a[i] + sum(a, i + 1, j)
}

// lemma sum_right of the Why3 file: summing from the right
sum_right :: lemma(a: []int, i, j: Zahl) {
	requires 0 <= i && i < j && j <= len(a)
	ensures sum(a, i, j) == sum(a, i, j - 1) + a[j - 1]
}

sum_split :: lemma(a: []int, i, j, k: Zahl) {
	requires 0 <= i && i <= j && j <= k && k <= len(a)
	decreases j - i
	ensures sum(a, i, k) == sum(a, i, j) + sum(a, j, k)
}
nonnegative :: lemma(a: []int, i, j: Zahl) {
	requires 0 <= i && i <= j && j <= len(a)
	requires forall k in 0..<len(a) :: a[k] >= 0
	decreases j - i
	ensures sum(a, i, j) >= 0
}
fits :: lemma(a: []int, i, j: Zahl) {
	requires 0 <= i && i <= j && j <= len(a)
	requires forall k in 0..<len(a) :: a[k] >= 0
	use sum_split(a, 0, i, j)
	use sum_split(a, 0, j, len(a))
	use nonnegative(a, 0, i)
	use nonnegative(a, j, len(a))
	use nonnegative(a, i, j)
	ensures 0 <= sum(a, i, j) && sum(a, i, j) <= sum(a, 0, len(a))
}
same_prefix :: lemma(a, b: []int, i: Zahl) {
	requires len(a) == len(b) && 0 <= i && i <= len(a)
	requires forall k in 0..<i :: a[k] == b[k]
	decreases i
	ensures forall k in 0..=i :: sum(a, 0, k) == sum(b, 0, k)
}
changed :: lemma(a, b: []int, i, j: Zahl) {
	requires len(a) == len(b) && 0 <= i && i < len(a) && 0 <= j && j <= len(a)
	requires 0 <= a[i] && 0 <= b[i]
	requires forall k in 0..<len(a) :: k != i ==> a[k] == b[k]
	decreases j
	ensures sum(b, 0, j) == sum(a, 0, j) + (b[i] - a[i] if i < j else 0)
}

// is_cumulative_array_for c a: c[i] is the sum of the first i cells of a
is_cumulative_array_for :: pred(c, a: []int) -> bool {
	len(c) == len(a) + 1 && forall i in 0..<len(c) :: c[i] == sum(a, 0, i)
}
*/

// Module Simple: the sum of a[i..j) in one pass
// @Verif requires 0 <= i && i <= j && j <= len(a) && forall k in 0..<len(a) :: a[k] >= 0 && sum(a, 0, len(a)) <= max(int)
// @Verif ensures result == sum(a, i, j)
query :: proc(a: []int, i, j: int) -> int {
	s := 0
	/* @Verif
	invariant s == sum(a, i, k)
	*/
	for k in i..<j {
		// @Verif use sum_right(a, i, k + 1)
		// @Verif use fits(a, i, k + 1)
		s += a[k]
	}
	return s
}

// Module CumulativeArray, create: the cumulative array of a
/* @Verif
requires 0 <= len(a) && forall k in 0..<len(a) :: a[k] >= 0 && sum(a, 0, len(a)) <= max(int)
ensures is_cumulative_array_for(result, a)
*/
create :: proc(a: []int) -> []int {
	l := len(a)
	s := make([]int, l + 1)
	/* @Verif
	invariant forall k in 0..<i :: s[k] == sum(a, 0, k)
	*/
	for i in 1..<l + 1 {
		// @Verif use sum_right(a, 0, i)
		// @Verif use fits(a, 0, i)
		s[i] = s[i - 1] + a[i - 1]
	}
	return s
}

// Module CumulativeArray, query: the sum of a[i..j) from the cumulative array, in constant time
/* @Verif
requires is_cumulative_array_for(c, a) && 0 <= i && i <= j && j < len(c) && forall k in 0..<len(a) :: a[k] >= 0 && sum(a, 0, len(a)) <= max(int)
ensures result == sum(a, i, j)
*/
query_cumulative :: proc(c, a: []int, i, j: int) -> int {
	// @Verif use sum_split(a, 0, i, j)
	// @Verif use fits(a, i, j)
	return c[j] - c[i]
}

// Module CumulativeArray, update: a[i] gets v, and the cumulative array follows
/* @Verif
requires is_cumulative_array_for(c, a) && is_disjoint(c, a) && 0 <= i && i < len(a) && 0 <= v && forall k in 0..<len(a) :: a[k] >= 0 && sum(a, 0, len(a)) <= max(int) && v <= max(int) - sum(a, 0, len(a))
ensures is_cumulative_array_for(c, a)
ensures a[i] == v
ensures forall k in 0..<len(a) :: k != i ==> a[k] == old(a)[k]
*/
update :: proc(c: []int, i: int, v: int, a: []int) {
	incr := v - a[i]
	a[i] = v
	// @Verif use same_prefix(old(a), a, i)
	// @Verif use changed(old(a), a, i, len(a))
	/* @Verif
	invariant forall k in j..<len(c) :: c[k] == old(c[k])
	invariant forall k in 0..<j :: c[k] == sum(a, 0, k)
	*/
	for j in i + 1..<len(c) {
		// @Verif use changed(old(a), a, i, j)
		// @Verif use fits(a, 0, j)
		c[j] += incr
	}
}
