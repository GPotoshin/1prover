package anagrammi

/*
All the ways to write 1, 2, 3 and 4 in a line, in order. It comes from a BASIC program for a home computer of the eighties. After the
proof in Why3: https://toccata.gitlabpages.inria.fr/toccata/gallery/anagrammi.en.html
*/

Line :: [4]int

/* @Verif
// each of 1, 2, 3 and 4 once
is_permutation :: pred(o: Line) {
	(forall i in 0..<4 :: 1 <= o[i] && o[i] <= 4) && (forall i in 0..<4, j in 0..<i :: o[i] != o[j])
}
is_before :: pred(a, b: Line) {
	a[0] < b[0] || a[0] == b[0] && (a[1] < b[1] || a[1] == b[1] && (a[2] < b[2] || a[2] == b[2] && a[3] < b[3]))
}
*/

// @Verif ensures forall k in 0..<len(lines) :: is_permutation(lines[k])
// @Verif ensures forall k in 0..<len(lines), j in 0..<k :: is_before(lines[j], lines[k])
// @Verif ensures forall o: Line :: is_permutation(o) ==> (exists k in 0..<len(lines) :: lines[k] == o)
anagrams :: proc() -> (lines: [dynamic]Line) {
	for a in 1..=4 {
		for b in 1..=4 {
			if b == a do continue
			for c in 1..=4 {
				if c == a || c == b do continue
				append(&lines, Line{a, b, c, 10 - (a + b + c)})
			}
		}
	}
	return
}
