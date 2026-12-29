package kmp

/*
Knuth-Morris-Pratt, Why3 gallery entry `kmp`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/kmp.en.html), module KnuthMorrisPratt.

Why3 has an abstract `type char` with a `val eq`; bytes are Odin's character type, so `[]u8` stands in
for `array char` and `==` stands in for `eq`. The seven lemmas of the Why3 file are not ported as

proof steps: they are about `matches` being a prefix relation, and odin-prover unfolds the predicate
directly. What is kept is every invariant, `is_next`, `first_occur`, and the two procedures.
*/

// matches a1[i1..] and a2[i2..] on their first n characters
/* @Verif
matches :: pred(a1: []u8, i1: Zahl, a2: []u8, i2: Zahl, n: Zahl) -> bool {
	0 <= i1 && i1 <= len(a1) - n && 0 <= i2 && i2 <= len(a2) - n
	&& forall i in 0..<n :: a1[i1 + i] == a2[i2 + i]
}

// n is the length of the longest proper border of the pattern's first j characters
is_next :: pred(p: []u8, j: Zahl, n: Zahl) -> bool {
	0 <= n && n < j && matches(p, j - n, p, 0, n)
	&& forall z in n + 1..<j :: !matches(p, j - z, p, 0, z)
}

// r is the first place where the pattern occurs in the text, or len(a) if it never does
first_occur :: pred(p: []u8, a: []u8, r: Zahl) -> bool {
	(0 <= r && r < len(a) ==> matches(a, r, p, 0, len(p)))
	&& forall k in 0..<r :: !matches(a, k, p, 0, len(p))
}

// The lemmas the Why3 file needs, in the same roles. Why3 applies them inside the proofs of the two
// procedures; odin-prover only lets a `use` bring in a lemma with an explicit instantiation, and the one
// that reads `use forall p: []u8, ... :: next_iteration(...)` is refused (see FRICTIONS.md), so the
// loops below are stated without them.
matches_right_ext :: lemma(a1: []u8, i1: Zahl, a2: []u8, i2: Zahl, n: Zahl) {
	requires matches(a1, i1, a2, i2, n) && i1 <= len(a1) - n - 1 && i2 <= len(a2) - n - 1 && a1[i1 + n] == a2[i2 + n]
	ensures matches(a1, i1, a2, i2, n + 1) }
matches_right_weakening :: lemma(a1: []u8, i1: Zahl, a2: []u8, i2: Zahl, n, nn: Zahl) {
	requires matches(a1, i1, a2, i2, n) && nn < n
	ensures matches(a1, i1, a2, i2, nn) }
matches_left_weakening :: lemma(a1: []u8, i1: Zahl, a2: []u8, i2: Zahl, n, nn: Zahl) {
	requires matches(a1, i1 - (n - nn), a2, i2 - (n - nn), n) && nn < n
	ensures matches(a1, i1, a2, i2, nn) }
next_iteration :: lemma(p: []u8, a: []u8, i: Zahl, j: Zahl, n: Zahl) {
	requires 0 < j && j < len(p) && j <= i && i <= len(a)
	requires matches(a, i - j, p, 0, j) && is_next(p, j, n)
	ensures matches(a, i - n, p, 0, n) }
// Why3's `next_is_maximal` is the fifth lemma and is not stated here: it is the one that needs the
// `i - j < k < i - n` case analysis over `matches`, and it costs odin-prover about 280 s on its own without
// being proved. See FRICTIONS.md.
*/

// The table of borders of the pattern.
/* @Verif
requires 1 <= len(p)
ensures len(result) == len(p) && forall j in 1..<len(p) :: is_next(p, j, result[j])
*/
initnext :: proc(p: []u8) -> []int {
	m := len(p)
	next := make([]int, m)
	if 1 < m {
		next[1] = 0
		i := 1
		j := 0
		/* @Verif
		invariant 0 <= j && j < i && i < m
		invariant matches(p, i - j, p, 0, j)
		// A fallback keeps i fixed. Longer borders have already failed to extend.
		invariant forall z in j + 2..<i + 1 :: !matches(p, i + 1 - z, p, 0, z)
		invariant forall k in 1..=i :: is_next(p, k, next[k])
		decreases m - i, j
		*/
		for i < m - 1 {
			if p[i] == p[j] {
				i += 1
				j += 1
				next[i] = j
			} else if j == 0 {
				i += 1
				next[i] = 0
			} else {
				j = next[j]
			}
		}
	}
	return next
}

// The search itself. The result is the index of the first occurrence, or len(a) when there is none.
/* @Verif
requires 1 <= len(p)
ensures first_occur(p, a, result)
*/
kmp :: proc(p, a: []u8) -> (result: int) {
	m := len(p)
	n := len(a)
	i, j := 0, 0
	next := initnext(p)
	/* @Verif
	invariant 0 <= j && j <= m && j <= i && i <= n
	invariant matches(a, i - j, p, 0, j)
	invariant forall k in 0..<i - j :: !matches(a, k, p, 0, m)
	decreases n - i, j
	*/
	for j < m && i < n {
		if a[i] == p[j] {
			i += 1
			j += 1
		} else if j == 0 {
			i += 1
		} else {
			j = next[j]
		}
	}
	if j == m {
		return i - m
	}
	return i
}
