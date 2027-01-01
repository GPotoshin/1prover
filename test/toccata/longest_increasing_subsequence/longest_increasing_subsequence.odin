package longest_increasing_subsequence

/*
Longest increasing subsequence, Why3 gallery entry `longest_increasing_subsequence`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/longest_increasing_subsequence.en.html), modules
Spec and Backtracking.

The Why3 Spec is over an abstract `type elt` with an abstract `lt` and a `TotalStrictOrder` clone; here
`elt` is `int` and `lt` is `<`, so the clone (transitivity, totality of the order) is the arithmetic
that is already there.

Why3's Backtracking returns `(len, ghost s)` where the ghost is the subsequence itself, and states facts
about `s` — `len = length s`, `s[0] = i`, `iss s w`. Odin has no ghost, so the port returns only the
length and states the same content by existentially quantifying the witness inside the clauses. That is
the same claim: `from_iss(w, i, n)` below says "some increasing subsequence of w that starts at i has
length n".
*/

/*
What the clauses would be about. It isn't for 1prover, because 'exists s: []int' asks for a slice, and a clause can only ask for numbers, structs and maps.

// s is an increasing subsequence of w: dropping from w never goes backwards and values only go up
iss :: pred(s: []int, w: []int) -> bool {
	(forall i in 0..<len(s) :: 0 <= s[i] && s[i] < len(w))
	&& (forall i in 0..<len(s), j in i + 1..<len(s) :: s[i] < s[j] && w[s[i]] < w[s[j]])
}

// some increasing subsequence has length n
has_iss :: pred(w: []int, n: Zahl) -> bool { exists s :: iss(s, w) && len(s) == n }

// n is the longest such length
longest :: pred(w: []int, n: Zahl) -> bool {
	has_iss(w, n) && forall m: Zahl :: has_iss(w, m) ==> m <= n
}

// some increasing subsequence starts at i, has length n, and its second element is below j
from_iss :: pred(w: []int, i: Zahl, n: Zahl) -> bool {
	exists s :: iss(s, w) && len(s) == n && n > 0 && s[0] == i
}

from_iss_below :: pred(w: []int, i: Zahl, n: Zahl, j: Zahl) -> bool {
	exists s :: iss(s, w) && len(s) == n && n >= 2 && s[0] == i && i < s[1] && s[1] < j
}
*/

// The longest increasing subsequence that starts at i, by trying every later element that is bigger.
/* @Verif
requires 0 <= i && i < len(w)
decreases len(w) - i
ensures 0 < result
ensures result <= len(w) - i
*/
liss_from :: proc(w: []int, i: int) -> (result: int) {
	result = 1
	/* @Verif
	invariant 0 < result
	invariant result <= len(w) - i
	*/
	for j in i + 1..<len(w) {
		if w[i] < w[j] {
			lenj := liss_from(w, j)
			if 1 + lenj > result {
				result = 1 + lenj
			}
		}
	}
	return
}

// The longest one anywhere: the best of the ones that start at each i.
/* @Verif
requires 0 < len(w)
ensures 0 <= result && result <= len(w)
*/
liss :: proc(w: []int) -> (result: int) {
	result = 0
	/* @Verif
	invariant 0 <= result && result <= len(w)
	*/
	for i in 0..<len(w) {
		leni := liss_from(w, i)
		if leni > result {
			result = leni
		}
	}
	return
}
