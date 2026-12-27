package verifythis_2017_odd_even_sort_rearranging

// VerifyThis 2017, challenge 3, alternative solution (Why3 gallery,
// examples/verifythis_2017_odd_even_sort_rearranging.mlw). Instead of counting inversions, termination is proved with the
// entropy sum i * (m - a[i]), where m is the maximum of the array: swapping a[i] > a[i+1] lowers it, so the passes
// cannot go on forever. The sorting scheme is the same odd-even transposition as in the sequential challenge-3 answer.

/* @Verif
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
	ok := false
	/* @Verif
	invariant !ok || is_sorted(a)
	invariant is_permutation(old(a), a)
	*/
	for !ok {
		ok = true
		// @Verif label L
		i := 1
		/* @Verif
		invariant 0 <= i && i <= len(a) + 1
		invariant is_permutation(old(a), a)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				my_swap(a, i, i + 1, m)
				ok = false
			}
			i += 2
		}
		i = 0
		/* @Verif
		invariant 0 <= i && i <= len(a) + 1
		invariant is_permutation(old(a), a)
		*/
		for i < len(a) - 1 {
			if a[i] > a[i + 1] {
				my_swap(a, i, i + 1, m)
				ok = false
			}
			i += 2
		}
	}
}
