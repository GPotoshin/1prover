package foveoos11_challenge1

// FoVeOOS 2011 verification competition, challenge 1 (Why3 gallery, examples/foveoos11_challenge1.mlw): the index of
// the largest element, found by moving two ends towards each other. While x <> y the smaller of a[x] and a[y] is
// crossed out by moving that end, so each of the two ends keeps an element that is at least everything already
// passed. The Why3 invariant is one clause about both ends; here it is the two ranges it is about.

/* @Verif
requires len(a) > 0
ensures 0 <= result && result < len(a)
ensures forall i in 0..<len(a) :: a[i] <= a[result]
*/
index_of_max :: proc(a: []int) -> int {
	x, y := 0, len(a) - 1
	/* @Verif
	invariant 0 <= x && x <= y && y < len(a)
	invariant forall i in 0..<x :: a[i] <= a[x] || a[i] <= a[y]
	invariant forall i in y + 1..<len(a) :: a[i] <= a[x] || a[i] <= a[y]
	decreases y - x
	*/
	for x != y {
		if a[x] <= a[y] {
			x += 1
		} else {
			y -= 1
		}
	}
	return x
}
