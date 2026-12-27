package wrap_lines

/*
Line wrapping, from the Toccata gallery (Why3), module WrapLines.

https://toccata.gitlabpages.inria.fr/toccata/gallery/wrap_lines.en.html

`index_of s c from` is the first index at or after `from` that holds `c`, or -1. `wrap_lines` turns the spaces of a
text into newlines so that every line is longer than `line_length`, and `wrap_lines_plus` does it for a text that
already has newlines: it breaks a line only at its last space, and only when that space is more than `line_length`
characters after the line's start.

Why3 models the text as `array char` with an abstract `type char` and a `val (=)`. Odin's character is a byte, so the
text is a `[]u8` and `==` is the source's `(=)`. Why3's two `val constant`s space and newline are the byte constants
below.
*/

// The two characters the algorithm knows about (Why3's `val constant space` and `val constant newline`).
space :: ' '
newline :: '\n'

/* @Verif
// Every line but the last has at least line_length characters: after the start of the file (i = -1) or after a
// newline at i, the next newline at j is at least line_length characters away.
at_least_line_length :: pred(s: []u8, line_length: Zahl) -> bool {
	forall i in -1..<len(s), j in i + 1..<len(s) ::
		(i == -1 || (0 <= i && i <= 0 && s[i] == newline)) ==> s[j] == newline ==> j - i >= line_length
}
*/

/* @Verif
requires 0 <= from && from <= len(s)
ensures (result == -1 && (forall i in from..<len(s) :: s[i] != c)) ||
	(0 <= from && from <= result && result < len(s) && s[result] == c &&
	(forall i in from..<result :: s[i] != c))
*/
index_of :: proc(s: []u8, c: u8, from: int) -> int {
	k := from
	/* @Verif
	invariant from <= k && k <= len(s)
	invariant forall i in from..<k :: s[i] != c
	decreases len(s) - k
	*/
	for k < len(s) {
		if s[k] == c {
			return k
		}
		k += 1
	}
	return -1
}

/* @Verif
requires forall i in 0..<len(s) :: s[i] != newline
ensures forall i in 0..<len(s) :: s[i] != old(s[i]) ==> (old(s[i]) == space && s[i] == newline)
ensures at_least_line_length(s, line_length)
*/
wrap_lines :: proc(s: []u8, line_length: int) {
	last_nl := -1
	last_sp := index_of(s, space, 0)
	/* @Verif
	invariant -1 <= last_nl && last_nl < len(s)
	invariant last_sp == -1 || (last_nl < last_sp && last_sp < len(s) && s[last_sp] == space)
	invariant forall i in last_nl + 1..<len(s) :: s[i] == old(s[i])
	invariant forall i in 0..<len(s) :: s[i] != old(s[i]) ==> (old(s[i]) == space && s[i] == newline)
	invariant forall i in last_nl + 1..<last_sp :: s[i] != newline
	invariant at_least_line_length(s, line_length)
	decreases 0 if last_sp == -1 else len(s) - last_sp
	*/
	for last_sp != -1 {
		if last_sp - last_nl > line_length {
			s[last_sp] = newline
			last_nl = last_sp
		}
		last_sp = index_of(s, space, last_sp + 1)
	}
}

/* @Verif
// Odin's int wraps and Why3's does not: `last_nl + line_length + 1` is computed here, so line_length is kept small
// enough that it cannot overflow for any index of s.
requires 0 <= line_length && line_length <= max(int) - len(s) - 1
ensures forall i in 0..<len(s) :: s[i] != old(s[i]) ==> (old(s[i]) == space && s[i] == newline)
ensures forall i in 0..<len(s) - line_length ::
	(forall j in i..=i + line_length :: s[j] != newline) ==>
	(forall j in i..=i + line_length :: s[j] != space)
ensures forall i in -1..<len(s) ::
	((0 <= i ==> s[i] == newline) ==>
		(forall j in i + 1..<len(s) + 1 ::
			(j <= len(s) && j <= i + line_length + 1) ==>
			((j < len(s) ==> (old(s[j]) == space || old(s[j]) == newline)) ==>
			(forall k in i + 1..<j :: s[k] == old(s[k])))))
*/
wrap_lines_plus :: proc(s: []u8, line_length: int) {
	last_nl := -1 // the last newline, or -1
	last_sp := -1 // the last space or newline, or -1
	/* @Verif
	invariant -1 <= last_nl && last_nl <= last_sp && last_sp < ind
	invariant 0 <= last_nl ==> s[last_nl] == newline
	invariant last_nl < last_sp ==> s[last_sp] == space
	invariant forall i in last_nl + 1..<ind :: s[i] != newline
	invariant forall i in last_sp + 1..<ind :: s[i] != space
	invariant forall i in 0..<ind :: s[i] != old(s[i]) ==> (old(s[i]) == space && s[i] == newline)
	invariant forall i in ind..<len(s) :: s[i] == old(s[i])
	invariant forall i in 0..<last_sp - line_length ::
		(forall j in i..=i + line_length :: s[j] != newline) ==>
		(forall j in i..=i + line_length :: s[j] != space)
	invariant forall i in -1..<len(s) ::
		((0 <= i ==> s[i] == newline) ==>
			(forall j in i + 1..<len(s) + 1 ::
				(j <= len(s) && j <= i + line_length + 1) ==>
				((j < len(s) ==> (old(s[j]) == space || old(s[j]) == newline)) ==>
				(forall k in i + 1..<j :: s[k] == old(s[k])))))
	*/
	for ind in 0..<len(s) {
		if s[ind] == newline {
			if last_nl < last_sp && last_nl + line_length + 1 < ind {
				s[last_sp] = newline
			}
			last_nl = ind
			last_sp = ind
		} else if s[ind] == space {
			if last_nl < last_sp && last_nl + line_length + 1 < ind {
				s[last_sp] = newline
				last_nl = last_sp
			}
			last_sp = ind
		}
	}
	if last_nl < last_sp && last_nl + line_length + 1 < len(s) {
		s[last_sp] = newline
	}
}
