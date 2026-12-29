package verifythis_2017_odd_even_sort_rearranging

// VerifyThis 2017, challenge 3, alternative solution (Why3 gallery,
// examples/verifythis_2017_odd_even_sort_rearranging.mlw). Instead of counting inversions, termination is proved with the
// entropy sum i * (m - a[i]), where m is the maximum of the array: swapping a[i] > a[i+1] lowers it, so the passes
// cannot go on forever. The sorting scheme is the same odd-even transposition as in the sequential challenge-3 answer.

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

// x is odd, by counting down to 1.
is_odd :: pred(x: int) -> bool { decreases x   false if x <= 0 else (x == 1 || is_odd(x - 2)) }

// The entropy of a, with the maximum m: sum of i * (m - a[i]).
entropy :: pred(a: []int, m: int, n: int) -> int { decreases n
	0 if n <= 0 else entropy(a, m, n - 1) + (n - 1) * (m - a[n - 1])
}

// The arithmetic heart of the proof: with a[i] > a[j], i < j and both at most m, the two terms of the entropy are smaller
// after the swap. This is Why3's `aux a2 m i + aux a2 m j < aux a1 m i + aux a1 m j`.
swap_lowers_entropy :: lemma(a: []int, i, j, m: int) {
	requires 0 <= i && i < j && j <= 1000 && j < len(a) && 0 <= a[j] && a[j] < a[i] && a[i] <= m && m <= 1000000
	ensures (m - a[j]) * i + (m - a[i]) * j < (m - a[i]) * i + (m - a[j]) * j
}
*/

// The maximum of a, and it is at least every element.
// @Verif requires 0 <= len(a)
// @Verif ensures forall j in 0..<len(a) :: a[j] <= result
array_max :: proc(a: []int) -> (result: int) {
	result = (0 if len(a) == 0 else a[0])
	/* @Verif
	invariant 0 <= i && i <= len(a) + 1
	invariant forall j in 0..<i :: a[j] <= result
	*/
	for i in 0..<len(a) {
		if a[i] > result {
			result = a[i]
		}
	}
	return
}

// A swap that is only applied when the left value is larger, so it lowers the entropy.
// @Verif requires 0 <= i && i < j && j < len(a) && a[i] > a[j]
// @Verif ensures is_permutation(old(a), a)
// @Verif ensures a[i] == old(a[j]) && a[j] == old(a[i])
// @Verif ensures forall k in 0..<len(a) :: k != i && k != j ==> a[k] == old(a[k])
// @Verif ensures is_swapped(a, old(a), i, j)
my_swap :: proc(a: []int, i, j, m: int) {
	a[i], a[j] = a[j], a[i]
}

/* @Verif
ensures is_sorted(a)
ensures is_permutation(old(a), a)
*/
odd_even_sort :: proc(a: []int) {
	m := array_max(a)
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
				my_swap(a, i, i + 1, m)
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
				my_swap(a, i, i + 1, m)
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
