package decrease1

import "core:fmt"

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
search_rec :: proc(a: []int, i: int) -> int {
	if i < len(a) {
		if a[i] == 0 do return i
		if a[i] > 0 do return search_rec(a, i + a[i])
		return search_rec(a, i + 1)
	}
	return -1
}

// The requires of search and search_rec, as a runtime check for the tests below.
contract_holds :: proc(a: []int) -> bool {
	for k in a do if k > max(int) - len(a) do return false
	for i in 0..<len(a) - 1 do if a[i + 1] < a[i] - 1 do return false
	return true
}

// odin run playground/mistral/toccata-next/decrease1
main :: proc() {
	arrays := [][]int{
		{},
		{0},
		{1},
		{2, 1},
		{0, 0, 0},
		{1, 2, 3},
		{5, 4, 3, 2, 1},
		{3, 2, 1, 0},
		{2, 1, 0},
		{4, 3, 2, 1, 0},
		{0, 1, 2},
		{1, 0, 5, 4},
		{-1, -2, -1, 0},
		{-3, -2, -1, 0},
		{2, 1, 0, -1, 0},
	}
	for a in arrays {
		assert(contract_holds(a))
		at := search(a)
		assert(at == search_rec(a, 0))
		// The first zero, counted naively.
		first := -1
		for x, j in a {
			if x == 0 {
				first = j
				break
			}
		}
		assert(at == first)
		// From every starting point search_rec finds the first zero at or after it.
		for i in 0..=len(a) {
			want := -1
			for j in i..<len(a) {
				if a[j] == 0 {
					want = j
					break
				}
			}
			assert(search_rec(a, i) == want)
		}
	}
	// Starting beyond the end finds nothing.
	assert(search_rec([]int{1, 0}, 5) == -1)
	assert(search_rec([]int{}, 3) == -1)
	fmt.println("ok")
}
