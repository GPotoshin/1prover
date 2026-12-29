package decrease1

// The first zero in a slice whose values never fall by more than one from one element to the
// next. Because of that a zero can not hide in the a[i] places after i, so a positive value
// makes the search jump ahead instead of stepping one by one.
//
// Ported from https://toccata.gitlabpages.inria.fr/toccata/gallery/decrease1.en.html

/* @Verif
// From one element to the next the value falls by at most one. With Zahl, because an int wraps.
decrease1 :: pred(a: []int) -> bool { forall i in 0..<len(a) - 1 :: Zahl(a[i + 1]) >= Zahl(a[i]) - 1 }

// Why a jump is safe: between i and j the value falls by at most j - i, so a zero sits at j >= i + a[i].
decrease1_induction :: lemma(a: []int, i, j: int) {
	requires decrease1(a) && 0 <= i && i <= j && j < len(a)
	ensures Zahl(a[j]) >= Zahl(a[i]) + i - j
}
*/

// The first zero, or -1 if there is none. The exception of the original is an early return here.
// The bound on the values is not in the original: WhyML counts without a limit, an int wraps, and
// i + a[i] would wrap around for large values.
// @Verif requires decrease1(a) && forall k in 0..<len(a) :: a[k] <= max(int) - len(a)
// @Verif ensures result == -1 && (forall j in 0..<len(a) :: a[j] != 0) || 0 <= result && result < len(a) && a[result] == 0 && forall j in 0..<result :: a[j] != 0
search :: proc(a: []int) -> int {
	i := 0
	for i < len(a) {
		if a[i] == 0 do return i
		if a[i] > 0 do i += a[i]
		else do i += 1
	}
	return -1
}

// The same search from i on, recursively.
// @Verif requires decrease1(a) && 0 <= i && forall k in 0..<len(a) :: a[k] <= max(int) - len(a)
// @Verif ensures result == -1 && (forall j in i..<len(a) :: a[j] != 0) || i <= result && result < len(a) && a[result] == 0 && forall j in i..<result :: a[j] != 0
// @Verif decreases max(0, len(a) - i)
search_rec :: proc(a: []int, i: int) -> int {
	if i < len(a) {
		if a[i] == 0 do return i
		if a[i] > 0 do return search_rec(a, i + a[i])
		return search_rec(a, i + 1)
	}
	return -1
}
