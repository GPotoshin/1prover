package verifythis_2017_odd_even_transposition_sort

// VerifyThis 2017, challenge 3, sequential version (Why3 gallery,
// examples/verifythis_2017_odd_even_transposition_sort.mlw). Repeatedly sweep the odd pairs (1,2), (3,4), ... and then
// the even pairs (0,1), (2,3), ...; a sweep that swaps nothing means the array is sorted, so the loop stops.
// Use the weighted sum from the alternative solution for the termination argument.

/* @Verif
// odd pairs are in order up to n: a[2i+1] <= a[2i+2]
odd_sorted :: pred(a: []int, n: int) -> bool { forall i in 0..<(n - 1) / 2 :: a[2*i + 1] <= a[2*i + 2] }

// even pairs are in order up to n: a[2i] <= a[2i+1]
even_sorted :: pred(a: []int, n: int) -> bool { forall i in 0..<n / 2 :: a[2*i] <= a[2*i + 1] }

// The two halves together give a sorted array.
odd_even_sorted :: lemma(a: []int, n: int) {
	requires 0 <= n && n <= len(a)
	requires odd_sorted(a, n) && even_sorted(a, n)
	ensures is_sorted(a, 0, n)
}

// An adjacent inversion swap decreases this unbounded weighted sum.
gap :: pred(x: Zahl) -> Zahl { max(int) - x }
weight :: pred(a: []int, n: Zahl) -> Nat {
	0 if n <= 0 else weight(a, n - 1) + (n - 1) * gap(a[n - 1])
}
difference :: lemma(a, b: []int, n, i: Zahl) {
	requires 0 <= i && i + 1 < len(a) && 0 <= n && n <= len(a)
	requires is_swapped(a, b, i, i + 1)
	decreases n
	ensures n <= i ==> weight(b, n) == weight(a, n)
	ensures n == i + 1 ==> weight(b, n) - weight(a, n) == i * (gap(a[i + 1]) - gap(a[i]))
	ensures i + 1 < n ==> weight(b, n) - weight(a, n) == gap(a[i]) - gap(a[i + 1])
}
lighter :: lemma(a, b: []int, n, i: Zahl) {
	requires 0 <= i && i + 1 < n && n <= len(a)
	requires a[i] > a[i + 1] && is_swapped(a, b, i, i + 1)
	use difference(a, b, n, i)
	ensures weight(b, n) < weight(a, n)
}

ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
odd_even_transposition_sort :: proc(a: []int) {
	if len(a) < 2 do return
	all_sorted := false
	/* @Verif
	decreases weight(a, len(a))
	invariant !all_sorted || is_sorted(a)
	invariant is_permutation(old(a), a)
	*/
	for !all_sorted {
		// @Verif label Pass
		all_sorted = true
		i := 1
		/* @Verif
		invariant 1 <= i && i <= len(a) && i % 2 == 1
		invariant is_permutation(old(a), a)
		invariant weight(a, len(a)) <= weight(at(a, Pass), len(a))
		invariant !all_sorted ==> weight(a, len(a)) < weight(at(a, Pass), len(a))
		invariant odd_sorted(a, i)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				// @Verif label Before
				a[i], a[i + 1] = a[i + 1], a[i]
				// @Verif use lighter(at(a, Before), a, len(a), i)
				all_sorted = false
			}
			i += 2
		}
		// @Verif assert odd_sorted(a, len(a))
		i = 0
		/* @Verif
		invariant 0 <= i && i <= len(a) && i % 2 == 0
		invariant is_permutation(old(a), a)
		invariant weight(a, len(a)) <= weight(at(a, Pass), len(a))
		invariant !all_sorted ==> weight(a, len(a)) < weight(at(a, Pass), len(a))
		invariant !all_sorted || odd_sorted(a, len(a))
		invariant even_sorted(a, i)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				// @Verif label Before
				a[i], a[i + 1] = a[i + 1], a[i]
				// @Verif use lighter(at(a, Before), a, len(a), i)
				all_sorted = false
			}
			i += 2
		}
		// @Verif assert even_sorted(a, len(a))
		if all_sorted {
			// @Verif use odd_even_sorted(a, len(a))
			return
		}
	}
}
