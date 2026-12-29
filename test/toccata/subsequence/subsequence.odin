package subsequence

// Subsequence (Why3 gallery, examples/subsequence.mlw).
//
// Why3 states it with a ghost function f: 'subsequence v u f' holds when f takes every character of v to a character of u,
// in a strictly increasing way, and 'is_subsequence v u' when such an f exists. odin-prover clauses have no function values, so
// the port says the same thing with the recursion those f's describe: from place i of v and place j of u, the rest of v is
// a subsequence of the rest of u when it is empty, or when the next character is taken from both, or when it is taken from
// u alone.

/* @Verif
subseq :: pred(v, u: string, i, j: Zahl) -> bool {
	decreases len(u) - j
	i >= len(v) || (j < len(u) && ((v[i] == u[j] && subseq(v, u, i + 1, j + 1)) || subseq(v, u, i, j + 1)))
}

// If a nonempty pattern matches, dropping its first byte still leaves a match.
// This justifies taking the first equal pair instead of trying both branches.
drop_first :: lemma(v, u: string, i, j: Zahl) {
	requires 0 <= i && i < len(v) && 0 <= j && j <= len(u) && subseq(v, u, i, j)
	ensures subseq(v, u, i + 1, j)
	decreases len(u) - j
}
*/

/* @Verif
requires 0 <= i && i <= len(v) && 0 <= j && j <= len(u)
ensures result == subseq(v, u, i, j)
decreases len(u) - j
*/
aux :: proc(v, u: string, i, j: int) -> bool {
	if i == len(v) do return true
	if j == len(u) do return false
	if v[i] == u[j] do return aux(v, u, i + 1, j + 1)
	return aux(v, u, i, j + 1)
}

// The program of the Why3 file: aux 0 0
// @Verif ensures result == subseq(v, u, 0, 0)
is_subsequence :: proc(v, u: string) -> bool {
	return aux(v, u, 0, 0)
}
