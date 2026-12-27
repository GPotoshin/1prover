package array_max

// The index of the largest element, by moving two ends towards each other. Challenge 1 of FoVeOOS 2011.
// @Verif requires len(a) > 0
// @Verif ensures 0 <= result && result < len(a) && forall x in a :: x <= a[result]
index_of_max :: proc(a: []int) -> int {
	x, y := 0, len(a) - 1
	for x != y do if a[x] <= a[y] do x += 1; else do y -= 1
	return x
}
