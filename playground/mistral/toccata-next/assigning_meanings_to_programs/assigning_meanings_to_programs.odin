package assigning_meanings_to_programs

import "core:fmt"

/*
Two program proofs from Floyd's "Assigning Meanings to Programs" (1967): the sum of the first elements of an array, and
division by repeated subtraction. Port of the Why3 example "assigning_meanings_to_programs" from the Toccata gallery,
https://toccata.gitlabpages.inria.fr/toccata/gallery/assigning_meanings_to_programs.en.html, after the Why3 source
https://github.com/kit-ty-kate/why3/blob/master/examples/assigning_meanings_to_programs.mlw.

Floyd counts from 1, and the Why3 source keeps that, so the sum reads a[1] to a[n] and never a[0].
*/

/* @Verif
// The sum a[lo] + ... + a[hi - 1]. It calculates with int and so overflows exactly when the code does.
sum_range :: pred(a: []int, lo, hi: int) -> int {
	0 if lo >= hi else sum_range(a, lo, hi - 1) + a[hi - 1]
}
*/

// The sum a[1] + ... + a[n], as Floyd wrote it. a[0] is not read.
// @Verif requires 0 <= n && n < len(a)
// @Verif ensures result == sum_range(a, 1, n + 1)
sum :: proc(a: []int, n: int) -> int {
	s := 0
	// @Verif invariant 1 <= i && i <= n + 1 && s == sum_range(a, 1, i)
	for i := 1; i <= n; i += 1 do s += a[i]
	return s
}

// Quotient and remainder of x divided by y, by subtracting y again and again.
// @Verif requires 0 <= x && 0 < y
// @Verif ensures 0 <= r && r < y && x == q * y + r
division :: proc(x, y: int) -> (q, r: int) {
	r = x
	for r >= y do r, q = r - y, q + 1
	return
}

main :: proc() {
	// The sum reads a[1] to a[n]; a[0] is a dummy that is never read.
	a := [?]int{100, 3, 1, 4, 1, 5}
	assert(sum(a[:], 5) == 14) // 3 + 1 + 4 + 1 + 5
	assert(sum(a[:], 1) == 3)
	assert(sum(a[:], 0) == 0) // no element is read
	b := [?]int{7}
	assert(sum(b[:], 0) == 0) // n = 0 is allowed even for a short array

	// Division: quotient and remainder.
	q, r := division(17, 5)
	assert(q == 3 && r == 2)
	q, r = division(0, 5)
	assert(q == 0 && r == 0) // x = 0
	q, r = division(3, 5)
	assert(q == 0 && r == 3) // x < y
	q, r = division(10, 5)
	assert(q == 2 && r == 0) // exact multiple
	q, r = division(7, 1)
	assert(q == 7 && r == 0) // y = 1
	q, r = division(100, 7)
	assert(q == 14 && r == 2 && 100 == q * 7 + r)

	fmt.println("assigning_meanings_to_programs: all assertions hold")
}
