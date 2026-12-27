package main

// @Verif requires r == 97
// @Verif ensures result == 2147483697
rune_default_wrong :: proc(r := 'a') -> int {
	return int(r + 2147483600)
}

// @Verif requires r == 97
// @Verif ensures result == -2147483599
rune_default :: proc(r := 'a') -> int {
	return int(r + 2147483600)
}

main :: proc() {
	assert(rune_default_wrong() == -2147483599)
	assert(rune_default() == -2147483599)
	assert(omitted() == -2147483599)
	assert(!boolean_default())
	assert(explicit_int() == 2147483697)
}

// @Verif ensures result == -2147483599
omitted :: proc() -> int { return rune_default() }

// @Verif ensures result == !flag
flip :: proc(flag := true) -> bool { return !flag }

// @Verif ensures !result
boolean_default :: proc() -> bool { return flip() }

// @Verif requires r == 97
// @Verif ensures result == 2147483697
explicit_int :: proc(r: int = 'a') -> int { return int(r + 2147483600) }
