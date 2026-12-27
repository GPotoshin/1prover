package probe

/* @Verif
suffix_max :: pred(h: []int, i: int) -> int { 0 if i >= len(h) else (h[i] if h[i] > suffix_max(h, i + 1) else suffix_max(h, i + 1)) }
water_at :: pred(h: []int, i: int) -> int { suffix_max(h, i) }

requires len(h) > 0
ensures result >= 0
*/
trap :: proc(h: []int) -> (result: int) {
	result = water_at(h, 0)
	return
}
