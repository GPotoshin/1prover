package control_flow

// The operators are allowed anywhere in a statement, and nothing is moved: what is written before them has already happened, and what comes after
// them hasn't.

Box :: struct { value: int }

// @Verif ensures ok == (x >= 0) && value == (x % 2 == 0)
flag :: proc(x: int) -> (value: bool, ok: bool) { return x % 2 == 0, x >= 0 }

// @Verif ensures result == x + 1
next :: proc(x: int) -> int { return x + 1 }

// Without the first one the second isn't even called.
// @Verif ensures ok == (x >= 0 && (x % 2 != 0 || y >= 0))
right_of_and :: proc(x, y: int) -> (value: bool, ok: bool) {
	value = (flag(x) or_return) && (flag(y) or_return)
	return value, true
}

// @Verif ensures ok == ((x if use_first else y) >= 0)
one_of_two :: proc(use_first: bool, x, y: int) -> (value: bool, ok: bool) {
	value = (flag(x) or_return) if use_first else (flag(y) or_return)
	return value, true
}

// @Verif requires y < 9223372036854775807 && y + x < 100 && x < 100 && y > -100
// @Verif ensures ok == (x >= 0) && value == (x + y + 2 if ok else 0)
after_a_call :: proc(x, y: int) -> (value: int, ok: bool) {
	value = next(y) + (present(x) or_return)
	return value, true
}

// @Verif ensures ok == (x < 0 || y >= 0)
only_if_needed :: proc(x, y: int) -> (value: bool, ok: bool) {
	value = x >= 0
	value &&= flag(y) or_return
	return value, true
}

// @Verif requires x < len(a) - 1
// @Verif ensures ok == (x >= 0) && (ok ==> a[x + 1] == 7) && (!ok ==> forall i in 0..<len(a) :: a[i] == old(a)[i])
as_index :: proc(a: []int, x: int) -> (value: int, ok: bool) {
	a[present(x) or_return] = 7
	return 0, true
}

// @Verif ensures p.value == 5 && value == 1 && ok == (x > 0)
change :: proc(p: ^Box, x: int) -> (value: int, ok: bool) { p.value = 5; return 1, x > 0 }

// @Verif ensures value == (6 if x > 0 else 0) && ok == (x > 0)
the_change_stays :: proc(x: int) -> (value: int, ok: bool) {
	box: Box
	value = change(&box, x) or_return
	value += box.value
	return value, true
}

// @Verif ensures result == (5 if x > 0 else 7)
or_else_after_a_change :: proc(x: int) -> int {
	box: Box
	n := change(&box, x) or_else 7
	return box.value if n == 1 else n
}

// The sum of all before the first one that is negative
// @Verif ensures result >= 0
in_a_condition :: proc(a: []int) -> int {
	count := 0
	for x in a {
		if flag(x) or_break do count += 1
	}
	return count
}

// @Verif ensures result == (0 if x < 0 else 3)
out_of_both_loops :: proc(x: int) -> (result: int) {
	outer: for _ in 0..<3 {
		for _ in 0..<1 do _ = present(x) or_break outer
		result += 1
	}
	return
}

check_anywhere :: proc() {
	for x in -2..=2 do for y in -2..=2 {
		_, ok := right_of_and(x, y); assert(ok == (x >= 0 && (x % 2 != 0 || y >= 0)))
		_, ok = one_of_two(x > 0, x, y); assert(ok == ((x if x > 0 else y) >= 0))
		_, ok = only_if_needed(x, y); assert(ok == (x < 0 || y >= 0))
		value, fine := after_a_call(x, y); assert(fine == (x >= 0) && value == (x + y + 2 if x >= 0 else 0))
	}
	a := []int{1, 2, 3}
	_, ok := as_index(a, -1); assert(!ok && a[0] == 1)
	_, ok = as_index(a, 1); assert(ok && a[2] == 7)
	assert(or_else_after_a_change(1) == 5 && or_else_after_a_change(0) == 7)
	assert(in_a_condition({2, 4, 1, -1, 2}) == 2)
	value, fine := the_change_stays(3); assert(value == 6 && fine)
	assert(out_of_both_loops(-1) == 0 && out_of_both_loops(0) == 3)
}
