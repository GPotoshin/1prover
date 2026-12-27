package verifythis_2017_odd_even_transposition_sort

// VerifyThis 2017, challenge 3, sequential version (Why3 gallery,
// examples/verifythis_2017_odd_even_transposition_sort.mlw). Repeatedly sweep the odd pairs (1,2), (3,4), ... and then
// the even pairs (0,1), (2,3), ...; a sweep that swaps nothing means the array is sorted, so the loop stops.
// Why3 proves termination with the number of inversions, which is its `variant`.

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

ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
odd_even_transposition_sort :: proc(a: []int) {
	all_sorted := false
	/* @Verif
	invariant !all_sorted || is_sorted(a)
	invariant is_permutation(old(a), a)
	*/
	for !all_sorted {
		all_sorted = true
		i := 1
		/* @Verif
		invariant 0 <= i && i <= len(a) + 1
		invariant is_permutation(old(a), a)
		invariant odd_sorted(a, i)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				a[i], a[i + 1] = a[i + 1], a[i]
				all_sorted = false
			}
			i += 2
		}
		i = 0
		/* @Verif
		invariant 0 <= i && i <= len(a) + 1
		invariant is_permutation(old(a), a)
		invariant !all_sorted || odd_sorted(a, len(a))
		invariant even_sorted(a, i)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				a[i], a[i + 1] = a[i + 1], a[i]
				all_sorted = false
			}
			i += 2
		}
	}
}
