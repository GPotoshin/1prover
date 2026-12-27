package or_else_test

// 'x or_else y' is x if there is one, and otherwise y.

// @Verif ensures ok == (x > 0) && (ok ==> value == x)
positive :: proc(x: int) -> (value: int, ok: bool) {
	if x > 0 do return x, true
	return
}

// @Verif ensures result == (x if x > 0 else 7)
positive_or_seven :: proc(x: int) -> int { return positive(x) or_else 7 }

// False for x = 0
// @Verif ensures result == (x if x >= 0 else 7)
positive_or_seven_wrong :: proc(x: int) -> int { return positive(x) or_else 7 }

// The right side is only calculated if it is needed, so nothing is divided by 0 here.
// @Verif ensures result == (x if x > 0 else 0)
divided :: proc(x: int) -> int { return positive(x) or_else (0 if x == 0 else x / x - 1) }

main :: proc() {
	for x in -3..=3 do assert(positive_or_seven(x) == (x if x > 0 else 7) && divided(x) == (x if x > 0 else 0))
	assert(positive_or_seven_wrong(0) != 0) // 0 breaks the clause: it says 0, and the procedure returns 7
}
