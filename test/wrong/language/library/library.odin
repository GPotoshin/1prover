package library

// What isn't true about them

// @Verif ensures result == max_value(a)
largest_wrong :: proc(a: []int) -> int {
	best := 0
	for x in a do best = max(best, x)
	return best
}

// @Verif requires 0 <= i && i < len(a)
// @Verif ensures unchanged(a)
changed_wrong :: proc(a: []int, i: int) { a[i] = 0 }

// @Verif requires i in 0..<len(a) && j in 0..<len(a) && a[i] == a[j]
// @Verif ensures i == j
same_wrong :: proc(a: []int, i, j: int) {}

// @Verif ensures Zahl(result) == Zahl(a) + b
add_wrong :: proc(a, b: u8) -> u8 { return a + b }

/* @Verif
prefix_wrong :: lemma(a, b: []int) { requires is_prefix(a, b) ensures is_prefix(b, a) }
sum_wrong :: lemma(a: []int) { ensures sum(a) >= 0 }
is_inside_wrong :: lemma(a, b: []int) { requires len(a) <= len(b) ensures is_subsequence(a, b) }
*/
