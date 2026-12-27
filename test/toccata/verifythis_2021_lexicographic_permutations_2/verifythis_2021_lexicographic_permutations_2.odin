package verifythis_2021_lexicographic_permutations_2

/*
The next permutation in lexicographic order, from the Toccata gallery (Why3), VerifyThis 2021:
`verifythis_2021_lexicographic_permutations_2.mlw`, module Permut.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_lexicographic_permutations_2.en.html

`next a` rearranges a in place into the next array in lexicographic order, or leaves it alone and returns false when a is
already the largest (descending). Three steps, as the source has them: find the longest descending suffix, find in that
suffix the last element greater than the one before it, swap them, and reverse the suffix.

The rest of that Why3 file is about a *generator*: `Permut.permut` collects every permutation of a into a queue of lists,
and `ArrayListConversions` moves between arrays and lists to feed it. Odin has no list of arrays that odin-prover can model
(two slices in a result: "a different number of names and results isn't supported"), so the port is the `next` step
itself, plus a counter that walks the whole sequence with it.
*/

/* @Verif
// x is lexicographically less than y: they agree up to some i, and x[i] < y[i] there.
lex_less :: pred(x, y: []int) -> bool {
	len(x) == len(y) &&
	(exists i in 0..<len(x) :: (forall j in 0..<i :: x[j] == y[j]) && x[i] < y[i])
}

// The array does not go up anywhere: it is the last of its permutations.
descending :: pred(a: []int) -> bool { forall i in 0..<len(a) - 1 :: a[i] >= a[i + 1] }

// The values are in order up from i: the tail of a permutation.
sorted_from :: pred(a: []int, i: Zahl) -> bool { forall k in i..<len(a) - 1 :: a[k] <= a[k + 1] }

// The values are in order down from i: the descending suffix next starts with.
descr_from :: pred(a: []int, i: Zahl) -> bool { forall k in i..<len(a) - 1 :: a[k] >= a[k + 1] }
*/

/* @Verif
// Why3's `next`. It returns false when a was already the last permutation, and then a is unchanged.
requires 0 <= len(a)
ensures is_permutation(old(a), a)
ensures !result ==> (forall i in 0..<len(a) - 1 :: a[i] >= a[i + 1])
ensures !result ==> (forall i in 0..<len(a) :: a[i] == old(a[i]))
ensures result ==> lex_less(old(a), a)
*/
next :: proc(a: []int) -> bool {
	n := len(a)
	i := n - 1
	/* @Verif
	invariant -1 <= i && i <= n - 1
	invariant forall k in i..<n - 1 :: a[k] >= a[k + 1]
	decreases i
	*/
	for i > 0 && a[i - 1] >= a[i] {
		i -= 1
	}
	if i <= 0 {
		return false
	}
	j := n - 1
	/* @Verif
	invariant i <= j && j <= n - 1
	invariant forall k in j + 1..<n :: a[k] <= a[i - 1]
	decreases j
	*/
	for a[j] <= a[i - 1] {
		j -= 1
	}
	a[i - 1], a[j] = a[j], a[i - 1]
	i0 := i
	j = n - 1
	/* @Verif
	invariant i0 <= i && i <= j + 1 && j < n
	invariant i + j == i0 + n - 1
	decreases j - i
	*/
	for i < j {
		a[i], a[j] = a[j], a[i]
		i += 1
		j -= 1
	}
	return true
}

/* @Verif
// The steps from a to the last permutation, counted by walking them with `next`, up to limit. The source bounds the same
// loop with `maxi base a - as_number base a`, the number of permutations left; that count is the limit here.
requires 0 <= len(a)
// The measure is `(limit - steps) * 2 + ...`, so the limit is kept small enough that it cannot overflow.
requires 0 <= limit && limit <= max(int) / 4
ensures is_permutation(old(a), a)
ensures 0 <= result && result <= limit
*/
count_next :: proc(a: []int, limit: int) -> (steps: int) {
	more := true
	/* @Verif
	invariant is_permutation(old(a), a)
	invariant 0 <= steps && steps <= limit
	decreases (limit - steps) * 2 + (1 if more else 0)
	*/
	for more && steps < limit {
		if next(a) {
			steps += 1
		} else {
			more = false
		}
	}
	return steps
}
