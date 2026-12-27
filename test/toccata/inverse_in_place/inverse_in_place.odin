package inverse_in_place

// Inverting a permutation in place (Why3 gallery, examples/inverse_in_place.mlw), algorithm I of Knuth, The Art of
// Computer Programming, volume 1, section 1.3.3, page 176, by Martin Clochard, Jean-Christophe Filliâtre and Andrei
// Paskevich. Each orbit is turned round where it lies, and a negative value -x-1 marks a position already visited: when
// the outer loop comes to it, -x-1 is turned back into x.
//
// Why3 writes ~ x for -x-1 and keeps that notation throughout. odin-prover has no ~ over a clause value or over an int here,
// so every ~ x of the original is written -x - 1, which is the same number: -1 is ~ 0, -m - 1 is ~ m.
// The predicate loopinvariant is the original's, with olda the array as it was.

/* @Verif
// Why3's is_permutation (a: array int), which says a is a permutation of 0 ..< length a on its own.
is_perm_itself :: pred(a: []int) -> bool {
	forall i in 0..<len(a) :: 0 <= a[i] && a[i] < len(a) && forall j in 0..<len(a) :: i != j ==> a[i] != a[j]
}

// Why3: numof (fun n -> m n >= 0) l r, how many of a[l ..< r] are not negative.
numof :: pred(a: []int, lo, hi: Zahl) -> Zahl { 0 if hi <= lo else (1 if a[hi - 1] >= 0 else 0) + numof(a, lo, hi - 1) }

loopinvariant :: pred(olda, a: []int, m, m2, n: Zahl) -> bool {
	forall e in 0..<n :: -n <= a[e] && a[e] < n
	&& forall e in m + 1..<n :: 0 <= a[e]
	&& forall e in m + 1..<n :: olda[a[e]] == e
	&& forall e in 0..<m2 + 1 :: a[e] >= 0 ==> olda[e] == a[e]
	&& forall e in 0..<m + 1 :: a[e] <= m
	&& forall e in 0..<m2 + 1 :: a[e] < 0 ==> olda[-a[e] - 1] == e && (-a[e] - 1 <= m ==> a[-a[e] - 1] < 0)
}
*/

/* @Verif
requires is_perm_itself(a)
ensures is_perm_itself(a)
ensures forall i in 0..<len(a) :: old(a)[a[i]] == i
*/
inverse_in_place :: proc(a: []int) {
	n := len(a)
	/* @Verif
	invariant loopinvariant(old(a), a, m, m, n)
	*/
	for m := n - 1; m >= 0; m -= 1 {
		i := a[m]
		if i >= 0 {
			// The first step of the orbit is written out before the loop, as in the original.
			a[m] = -1
			j := -m - 1
			k := i
			i = a[i]
			/* @Verif
			invariant a[k] == i && i <= m && 0 <= k && k <= m && -m - 1 <= j && j < 0
			invariant old(a)[-j - 1] == k && a[-j - 1] < 0 && a[m] < 0
			invariant forall e in 0..<m :: a[e] < 0 ==> a[e] != j
			invariant loopinvariant(old(a), a, m, m - 1, n)
			decreases numof(a, 0, n)
			*/
			for i >= 0 {
				a[k] = j
				j = -k - 1
				k = i
				i = a[k]
			}
			assert(k == m)
			i = j
		}
		// Why3: assert { (old a)[~ i] = m }; in Odin there is no old(a) in code, so it stays a note.
		a[m] = -i - 1
	}
}
