package library

// What everybody can use, from built_in.1prover. A definition of the same name in a file is always the one that counts.

// @Verif requires forall i in 0..=len(a) :: fits(int, sum(a[:i]))
// @Verif ensures result == sum(a)
total :: proc(a: []int) -> (result: int) {
	for x in a do result += x
	return
}

// @Verif requires len(a) > 0
// @Verif ensures result == max_value(a)
largest :: proc(a: []int) -> int {
	best := a[0]
	for x in a[1:] do best = max(best, x)
	return best
}

// @Verif ensures unchanged(a)
nothing :: proc(a: []int) {}

// @Verif requires 0 <= i && i < len(a)
// @Verif ensures unchanged(a)
swap_twice :: proc(a: []int, i: int) {
	a[i], a[0] = a[0], a[i]
	a[i], a[0] = a[0], a[i]
}

// @Verif requires is_unique(a) && i in 0..<len(a) && j in 0..<len(a) && a[i] == a[j]
// @Verif ensures i == j
same :: proc(a: []int, i, j: int) {}

// @Verif requires fits(u8, Zahl(a) + b)
// @Verif ensures Zahl(result) == Zahl(a) + b
add :: proc(a, b: u8) -> u8 { return a + b }

/* @Verif
sum_join :: lemma(a: []int, i: int) {
	requires i in 0..=len(a)
	ensures sum(a) == sum(a[:i]) + sum(a[i:])
}
both_ends :: lemma(a: []int, i: int) { requires i in 0..=len(a) ensures is_prefix(a[:i], a) && is_suffix(a[i:], a) }
sum_empty :: lemma(a: []int) { requires len(a) == 0 ensures sum(a) == 0 && product(a) == 1 && is_unique(a) }
is_inside :: lemma(a: []int) { ensures is_subsequence(a, a) }
largest_is_in :: lemma(a: []int) { requires len(a) > 0 ensures exists x in a :: x == max_value(a) }
largest_is_largest :: lemma(a: []int) { requires len(a) > 0 ensures forall x in a :: x <= max_value(a) }
*/
