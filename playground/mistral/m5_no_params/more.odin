package m5_no_params

// A break that is not a return.
// @Verif ensures result == 0
loop_break :: proc() -> int {
	result := 0
	/* @Verif invariant result == 1 */
	for i in 0 ..< 3 {
		result += 1
	}
	return result
}

// No result at all.
// @Verif ensures false
nothing_at_all :: proc() {
	x := 0
	x += 1
}

// Two procedures without parameters that never return.
// @Verif ensures false
around1 :: proc() -> int { return around2() }
// @Verif ensures false
around2 :: proc() -> int { return around1() }
