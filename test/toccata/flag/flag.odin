package flag

Color :: enum { Blue, White, Red }

// Dijkstra's national flag: first everything blue, then white, then red
//
//	0        b         i        r        len(a)
//	|  Blue  |  White  |   ?    |  Red   |
//
/* @Verif
is_all :: pred(a: []Color, from, to: int, c: Color) -> bool { forall k in from..<to :: a[k] == c }
ensures exists b, r: int :: is_all(a, 0, b, .Blue) && is_all(a, b, r, .White) && is_all(a, r, len(a), .Red)
ensures is_permutation(a, old(a))
*/
dutch_flag :: proc(a: []Color) {
	b, i, r := 0, 0, len(a)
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
