package control_flow

// For all four operators, boolean true means success.
// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + 1
present :: proc(x: int) -> (value: int, ok: bool) {
	if x >= 0 do return x + 1, true
	return 0, false
}

// @Verif ensures result == (x + 1 if x >= 0 else 7)
or_else_value :: proc(x: int) -> int { return present(x) or_else 7 }

// @Verif ensures result == (x >= 0)
or_return_flag :: proc(x: int) -> bool {
	value := present(x) or_return
	_ = value
	return true
}

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + 1
// @Verif ensures !ok ==> value == 0
or_return_pair :: proc(x: int) -> (value: int, ok: bool) {
	value = present(x) or_return
	return value, true
}

// @Verif ensures result == (x + 1 if x >= 0 else 7)
or_break_once :: proc(x: int) -> int {
	result := 7
	for _ in 0..<1 {
		value := present(x) or_break
		result = value
	}
	return result
}

// The first call fails and continues; the second succeeds and adds one.
// @Verif ensures result == 1
or_continue_sum :: proc() -> int {
	result := 0
	for i in 0..<2 {
		value := present(i - 1) or_continue
		result += value
	}
	return result
}

// @Verif ensures result == (x >= 0)
named_flag :: proc(x: int) -> (result: bool) {
	value := present(x) or_return
	_ = value
	return true
}

// @Verif ensures result == (x >= 0)
status_only :: proc(x: int) -> bool { return x >= 0 }

// The call has only its status result, so a successful or_return leaves no value.
// @Verif ensures result == (x >= 0)
or_return_statement :: proc(x: int) -> bool {
	status_only(x) or_return
	return true
}

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> a == x + 1 && b == x + 2
triple :: proc(x: int) -> (a: int, b: int, ok: bool) {
	if x >= 0 do return x + 1, x + 2, true
	return 0, 0, false
}

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> a == x + 1 && b == x + 2
// @Verif ensures !ok ==> a == 0 && b == 0
or_return_triple :: proc(x: int) -> (a: int, b: int, ok: bool) {
	a, b = triple(x) or_return
	return a, b, true
}

// Odin keeps the preceding named results on an early return; only the last one is replaced by the status.
// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + 1
// @Verif ensures !ok ==> value == 99
stale_named :: proc(x: int) -> (value: int, ok: bool) {
	value = 99
	ok = true
	value = present(x) or_return
	return value, true
}

main :: proc() {
	for x in -2..=2 {
		assert(or_else_value(x) == (x + 1 if x >= 0 else 7))
		assert(or_return_flag(x) == (x >= 0))
		value, ok := or_return_pair(x)
		assert(ok == (x >= 0))
		if ok do assert(value == x + 1)
		else do assert(value == 0)
		assert(named_flag(x) == (x >= 0))
		assert(or_return_statement(x) == (x >= 0))
		a, b, triple_ok := or_return_triple(x)
		assert(triple_ok == (x >= 0))
		if triple_ok {
			assert(a == x + 1)
			assert(b == x + 2)
		} else {
			assert(a == 0)
			assert(b == 0)
		}
		stale_value, stale_ok := stale_named(x)
		assert(stale_ok == (x >= 0))
		if stale_ok do assert(stale_value == x + 1)
		else do assert(stale_value == 99)
		assert(or_break_once(x) == (x + 1 if x >= 0 else 7))
	}
	assert(or_continue_sum() == 1)
	check_status()
	check_anywhere()
}
