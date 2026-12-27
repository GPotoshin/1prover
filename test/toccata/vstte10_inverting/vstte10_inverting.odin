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
*/

/* @Verif
requires n == len(a) && n == len(b) && injective(a, n) && in_range(a, n)
// Why3's arrays are distinct references; Odin slices may share, so the two are said to be apart.
requires is_disjoint(a, b)
ensures injective(b, n)
*/
inverting :: proc(a, b: []int, n: int) {
	/* @Verif
	invariant forall j in 0..<i :: b[a[j]] == j
	*/
	for i in 0..<n {
		b[a[i]] = i
	}
}

/* @Verif
requires n == len(a) && injective(a, n) && in_range(a, n)
ensures len(result) == n && injective(result, n)
ensures forall i in 0..<n :: result[a[i]] == i
*/
inverting2 :: proc(a: []int, n: int) -> []int {
	b := make([]int, n)
	/* @Verif
	invariant forall j in 0..<i :: b[a[j]] == j
	*/
	for i in 0..<n {
		b[a[i]] = i
	}
	return b
}
