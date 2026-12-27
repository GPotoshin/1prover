package flag2

Color :: enum { Blue, White, Red }

// Dijkstra's national flag: first everything blue, then white, then red
//
//	0        b         i        r        len(a)
//	|  Blue  |  White  |   ?    |  Red   |
//
/* @Verif
// The same with a definition of its own for how often a color is there, as in the second version of the original
count :: pred(a: []Color, c: Color, n: Zahl) -> Nat { 0 if n <= 0 else count(a, c, n - 1) + (1 if a[n - 1] == c else 0) }
is_count_equal :: lemma(a: []Color, c: Color, n: int) { requires 0 <= n && n <= len(a) ensures count(a, c, n) == count_equal(a, c, 0, n) }
is_all :: pred(a: []Color, from, to: int, c: Color) -> bool { forall k in from..<to :: a[k] == c }
ensures exists b, r: int :: is_all(a, 0, b, .Blue) && is_all(a, b, r, .White) && is_all(a, r, len(a), .Red)
ensures forall c: Color :: count(a, c, len(a)) == old(count(a, c, len(a)))
*/
dutch_flag :: proc(a: []Color) {
	b, i, r := 0, 0, len(a)
	// @Verif invariant is_permutation(a, old(a))
	// @Verif invariant is_all(a, 0, b, .Blue) && is_all(a, b, i, .White) && is_all(a, r, len(a), .Red)
	for i < r {
		switch a[i] {
		case .Blue:
			a[b], a[i] = a[i], a[b]
			b += 1
			i += 1
		case .White:
			i += 1
		case .Red:
			r -= 1
			a[r], a[i] = a[i], a[r]
		}
	}
}
