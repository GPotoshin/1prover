package vstte10_inverting

// VSTTE'10 competition, problem 2: inverting an injection (Why3 gallery, examples/vstte10_inverting.mlw), by
// Jean-Christophe Filliâtre. Wherever i is, b[a[i]] gets i: a is an injection into 0 ..< n, so the second array holds
// the inverse of a on the values a reaches.
//
// Why3 borrows injective and range from map.MapInjection; here they are the two preds below, and the second procedure
// is inverting2 of the original, which makes the array itself.

/* @Verif
injective :: pred(a: []int, n: Zahl) -> bool { forall i in 0..<n, j in 0..<n :: i != j ==> a[i] != a[j] }

in_range :: pred(a: []int, n: Zahl) -> bool { forall i in 0..<n :: 0 <= a[i] && a[i] < n }

// Count the entries strictly below k. Each step in k adds at most one
// because a is injective. Equality at n therefore forces every step.
below :: func(a: []int, k, i: Zahl) -> Nat {
	0 if i <= 0 else below(a, k, i - 1) + (1 if a[i - 1] < k else 0)
}
step :: lemma(a: []int, k, i: Zahl) {
	requires 0 <= i && i <= len(a)
	decreases i
	ensures below(a, k + 1, i) == below(a, k, i) + count_equal(a, k, 0, i)
}
all_below :: lemma(a: []int, k, i: Zahl) {
	requires 0 <= i && i <= len(a) && forall j in 0..<i :: a[j] < k
	decreases i
	ensures below(a, k, i) == i
}
none_below :: lemma(a: []int, i: Zahl) {
	requires 0 <= i && i <= len(a) && forall j in 0..<i :: 0 <= a[j]
	decreases i
	ensures below(a, 0, i) == 0
}
at_most :: lemma(a: []int, k: Zahl) {
	requires 0 <= k && k <= len(a) && below(a, 0, len(a)) == 0
	requires forall v in 0..<len(a) :: count_equal(a, v, 0, len(a)) <= 1
	decreases k
	ensures below(a, k, len(a)) <= k
}
cover :: lemma(a: []int, k: Zahl) {
	requires 0 <= k && k <= len(a) && below(a, 0, len(a)) == 0 && below(a, k, len(a)) == k
	requires forall v in 0..<len(a) :: count_equal(a, v, 0, len(a)) <= 1
	decreases k
	assert k > 0 ==> below(a, k - 1, len(a)) <= k - 1
	assert k > 0 ==> below(a, k - 1, len(a)) == k - 1
	ensures forall v in 0..<k :: count_equal(a, v, 0, len(a)) == 1
}
*/

/* @Verif
requires n == len(a) && n == len(b) && injective(a, n) && in_range(a, n)
// Why3's arrays are distinct references; Odin slices may share, so the two are said to be apart.
requires is_disjoint(a, b)
ensures injective(b, n)
ensures forall i in 0..<n :: b[a[i]] == i
*/
inverting :: proc(a, b: []int, n: int) {
	/* @Verif
	invariant forall v in 0..<n :: count_equal(a, v, 0, i) <= 1
	invariant forall v in 0..<n :: count_equal(a, v, 0, i) > 0 ==> 0 <= b[v] && b[v] < i && a[b[v]] == v
	invariant forall j in 0..<i :: b[a[j]] == j
	*/
	for i in 0..<n {
		b[a[i]] = i
	}
	// @Verif use none_below(a, n)
	// @Verif use all_below(a, n, n)
	// @Verif use cover(a, n)
}

/* @Verif
requires n == len(a) && injective(a, n) && in_range(a, n)
ensures len(result) == n && injective(result, n)
ensures forall i in 0..<n :: result[a[i]] == i
*/
inverting2 :: proc(a: []int, n: int) -> []int {
	b := make([]int, n)
	inverting(a, b, n)
	return b
}
