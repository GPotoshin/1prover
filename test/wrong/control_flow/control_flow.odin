package wrong

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + 1
present :: proc(x: int) -> (value: int, ok: bool) {
	if x >= 0 do return x + 1, true
	return 0, false
}

// False at x = 0: the call succeeds, so the result is 1, not 7.
// @Verif ensures result == (x + 1 if x > 0 else 7)
or_else_value_wrong :: proc(x: int) -> int { return present(x) or_else 7 }

// False at x = 0: success reaches the final true return.
// @Verif ensures result == (x < 0)
or_return_flag_wrong :: proc(x: int) -> bool {
	value := present(x) or_return
	_ = value
	return true
}

// False at x = 0: the call succeeds and ok is true.
// @Verif ensures ok == (x < 0)
or_return_pair_wrong :: proc(x: int) -> (value: int, ok: bool) {
	value = present(x) or_return
	return value, true
}

// False at x = 0: the call succeeds and result is 1.
// @Verif ensures result == (x + 1 if x > 0 else 7)
or_break_once_wrong :: proc(x: int) -> int {
	result := 7
	for _ in 0..<1 {
		value := present(x) or_break
		result = value
	}
	return result
}

// False: continuing after the first failure lets the second call add one.
// @Verif ensures result == 0
or_continue_sum_wrong :: proc() -> int {
	result := 0
	for i in 0..<2 {
		value := present(i - 1) or_continue
		result += value
	}
	return result
}

// False at x = 0: a named single result gets the same early false return.
// @Verif ensures result == (x < 0)
named_flag_wrong :: proc(x: int) -> (result: bool) {
	value := present(x) or_return
	_ = value
	return true
}

// @Verif ensures result == (x >= 0)
status_only :: proc(x: int) -> bool { return x >= 0 }

// False at x = 0: a status-only call succeeds and reaches the final true return.
// @Verif ensures result == (x < 0)
or_return_statement_wrong :: proc(x: int) -> bool {
	status_only(x) or_return
	return true
}

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> a == x + 1 && b == x + 2
triple :: proc(x: int) -> (a: int, b: int, ok: bool) {
	if x >= 0 do return x + 1, x + 2, true
	return 0, 0, false
}

// False at x = 0: all three results are returned successfully.
// @Verif ensures ok == (x < 0)
or_return_triple_wrong :: proc(x: int) -> (a: int, b: int, ok: bool) {
	a, b = triple(x) or_return
	return a, b, true
}

// False at x = -1: Odin preserves the preceding named value 99 on the early return.
// @Verif ensures !ok ==> value == 0
stale_named_wrong :: proc(x: int) -> (value: int, ok: bool) {
	value = 99
	ok = true
	value = present(x) or_return
	return value, true
}

// Odin entry point for this folder. The contracts above are deliberately false;
// these assertions check the behavior that the verifier must not prove them from.
main :: proc() {
	for x in -2..=2 {
		assert(or_else_value_wrong(x) == (x + 1 if x >= 0 else 7))
		assert(or_return_flag_wrong(x) == (x >= 0))
		value, ok := or_return_pair_wrong(x)
		assert(ok == (x >= 0))
		assert(named_flag_wrong(x) == (x >= 0))
		assert(or_return_statement_wrong(x) == (x >= 0))
		a, b, triple_ok := or_return_triple_wrong(x)
		assert(triple_ok == (x >= 0))
		if triple_ok {
			assert(a == x + 1)
			assert(b == x + 2)
		} else {
			assert(a == 0)
			assert(b == 0)
		}
		stale_value, stale_ok := stale_named_wrong(x)
		assert(stale_ok == (x >= 0))
		if stale_ok do assert(stale_value == x + 1)
		else do assert(stale_value == 99)
		assert(or_break_once_wrong(x) == (x + 1 if x >= 0 else 7))
	}
	assert(or_continue_sum_wrong() == 1)
	check_status_wrong()
}
