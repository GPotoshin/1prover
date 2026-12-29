package pancake_sorting

// Pancake sorting: the only move is to turn over the top few pancakes, so the biggest one is brought to the top and then
// turned to its place. The array ends up sorted from big to small, which is what the original's `sorted a hi` says:
// forall j1 j2. 0 <= j1 <= j2 < hi -> a[j1] >= a[j2].

/* @Verif
// What the array looks like after the part from i on is turned over, and nothing else moves.
flipped :: pred(now, before: []int, i: Zahl) -> bool {
	0 <= i && i < len(now) && len(now) == len(before) &&
	(forall j in 0..<i :: now[j] == before[j]) &&
	forall j in i..<len(now) :: now[j] == before[len(before) - 1 - (j - i)]
}

// The same, after k of the swaps of the flipping loop: both ends are done, the middle is not yet.
flip_after :: pred(now, before: []int, i, k: Zahl) -> bool {
	0 <= i && i < len(now) && len(now) == len(before) && 0 <= k &&
	(forall j in 0..<i :: now[j] == before[j]) &&
	(forall j in i..<i + k :: now[j] == before[len(before) - 1 - (j - i)]) &&
	(forall j in i + k..<len(now) - k :: now[j] == before[j]) &&
	forall j in len(now) - k..<len(now) :: now[j] == before[len(before) - 1 - (j - i)]
}
*/

// Turning over the part from i to the end.

/* @Verif
requires 0 <= i && i < len(a)
ensures flipped(a, old(a), i)
ensures is_permutation(old(a), a)
*/
flip :: proc(a: []int, i: int) {
	n := len(a)
	/* @Verif
	invariant 2 * k <= n - i
	invariant flip_after(a, old(a), i, k)
	invariant is_permutation(old(a), a)
	*/
	for k in 0..<(n - i) / 2 {
		a[i + k], a[n - 1 - k] = a[n - 1 - k], a[i + k]
	}
}

/* @Verif
ensures is_sorted_down(a)
ensures is_permutation(old(a), a)
*/
pancake_sort :: proc(a: []int) {
	/* @Verif
	invariant is_sorted_down(a, 0, i)
	invariant forall j1 in 0..<i, j2 in i..<len(a) :: a[j1] >= a[j2]
	invariant is_permutation(old(a), a)
	*/
	for i in 0..<len(a) {
		// 1. look for the biggest of a[i..]
		m := i
		/* @Verif
		invariant i <= m && m < len(a)
		invariant forall j in i..<k :: a[j] <= a[m]
		*/
		for k in i + 1..<len(a) {
			if a[k] > a[m] do m = k
		}
		// 2. then flip the pancakes to put it at index i
		if m == i do continue
		// @Verif ghost biggest := a[m]
		if m < len(a) - 1 do flip(a, m)
		// @Verif assert a[len(a) - 1] == biggest
		// @Verif assert forall k in i..<len(a) :: a[k] <= biggest
		flip(a, i)
	}
}
