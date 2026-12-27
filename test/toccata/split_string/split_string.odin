package split_string

// Splitting a string according to a character separator (Why3 gallery, examples/split_string.mlw, module SplitString).
//
// A string is a sequence of characters and the result is a sequence of strings, so that 'concat ss sep == s' - the
// pieces joined again with the separator give the string back. The port keeps a string where Why3 has 'seq char', and
// the pieces in an array whose length is the count of them.
//
// Why3 splits into one piece more than there are separators, and 'limit' stops it there: with limit l the result has at
// most l pieces, and the last of those may still hold separators.

/* @Verif
// Nothing in the string is the separator
notin :: pred(s: string, sep: byte) -> bool { forall i in 0..<len(s) :: s[i] != sep }

// How long the pieces are together, with one separator between them: what 'concat ss sep == s' says is len(s).
// (The clause that uses it - 'joined_length(result, sep, len(result)) == len(s)' - is not kept by odin-prover, see FRICTIONS.md.)
joined_length :: pred(ss: []string, sep: byte, n: Zahl) -> Zahl {
	decreases n
	0 if n <= 0 else len(ss[0]) if n == 1 else joined_length(ss, sep, n - 1) + 1 + len(ss[n - 1])
}
*/

/* @Verif
requires limit == -1 || limit >= 1
ensures len(result) >= 1
ensures limit == -1 || len(result) <= limit
ensures forall j in 0..<len(result) - 1 :: notin(result[j], sep)
ensures len(result) == limit || notin(result[len(result) - 1], sep)
*/
split_string :: proc(s: string, sep: byte, limit: int) -> []string {
	if limit == 1 {
		only := make([]string, 1)
		only[0] = s
		return only
	}
	ss := make([]string, len(s) + 2)
	n := 0
	i, b := 0, 0
	/* @Verif
	invariant 0 <= b && b <= i && i <= len(s)
	invariant 0 <= n && n <= i + 1
	invariant limit == -1 || n < limit - 1
	invariant forall j in 0..<n :: notin(ss[j], sep)
	invariant forall j in b..<i :: s[j] != sep
	decreases len(s) - i
	*/
	for i < len(s) {
		if s[i] == sep {
			ss[n] = s[b:i]
			n += 1
			// Why3: if length ss = limit - 1 then return snoc ss s[i+1..]
			if n == limit - 1 {
				ss[n] = s[i + 1:]
				return ss[:n + 1]
			}
			b = i + 1
		}
		i += 1
	}
	ss[n] = s[b:]
	return ss[:n + 1]
}

// The number of pieces, as the length of the result.
// @Verif ensures result >= 1
pieces :: proc(s: string, sep: byte) -> int {
	return len(split_string(s, sep, -1))
}
