package control_unsupported

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value
flag :: proc(x: int) -> (value: bool, ok: bool) {
	return x >= 0, x >= 0
}

// @Verif ensures ok == (x >= 0 && y >= 0)
right_and :: proc(x, y: int) -> (value: bool, ok: bool) {
	value = (flag(x) or_return) && (flag(y) or_return)
	return value, true
}

// @Verif ensures ok == (x == 0 || y >= 0)
conditional :: proc(x, y: int) -> (value: bool, ok: bool) {
	value = (flag(x) or_return) if x == 0 else (flag(y) or_return)
	return value, true
}

// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + 1
present :: proc(x: int) -> (value: int, ok: bool) {
	if x >= 0 do return x + 1, true
	return 0, false
}

// @Verif ensures result == x + 1
next :: proc(x: int) -> int { return x + 1 }

// The ordinary call on the left is evaluated first in Odin. Moving the right operator before it would change that order.
// @Verif ensures ok == (x >= 0)
// @Verif ensures ok ==> value == x + y + 2
// @Verif ensures !ok ==> value == 0
order_after_call :: proc(x, y: int) -> (value: int, ok: bool) {
	value = next(y) + (present(x) or_return)
	return value, true
}

// When the left side is false, Odin skips the right side of &&= completely.
// @Verif ensures value == (x >= 0)
// @Verif ensures ok == (x < 0 || y >= 0)
compound :: proc(x, y: int) -> (value: bool, ok: bool) {
	value = x >= 0
	value &&= (flag(y) or_return)
	return value, true
}

// @Verif requires x < 0 || x + 1 < len(a)
// @Verif ensures ok == (x >= 0)
// @Verif ensures value == 0
lhs :: proc(a: []int, x: int) -> (value: int, ok: bool) {
	a[(present(x) or_return)] = 7
	return 0, true
}

Box :: struct { value: int }

mutate :: proc(x: ^Box) -> (value: int, ok: bool) {
	x.value = 99
	return 7, true
}

// Odin reads the first right-hand side before mutate(&x). The generated operand may not move that read after the write.
// @Verif ensures y.value == input.value && z == 7 && ok
stale_read :: proc(input: Box) -> (y: Box, z: int, ok: bool) {
	x := input
	y, z = x, mutate(&x) or_return
	return y, z, true
}

main :: proc() {
	for x in -1..=1 do for y in -1..=1 {
		value, ok := right_and(x, y)
		assert(ok == (x >= 0 && y >= 0))
		if ok do assert(value)
		conditional_value, conditional_ok := conditional(x, y)
		assert(conditional_ok == (x == 0 || y >= 0))
		if conditional_ok do assert(conditional_value)
		ordered_value, ordered_ok := order_after_call(x, y)
		assert(ordered_ok == (x >= 0))
		if ordered_ok do assert(ordered_value == x + y + 2)
		else do assert(ordered_value == 0)
		compound_value, compound_ok := compound(x, y)
		assert(compound_value == (x >= 0))
		assert(compound_ok == (x < 0 || y >= 0))
	}
	a := make([]int, 4)
	for x in -1..=1 {
		value, ok := lhs(a, x)
		assert(value == 0)
		assert(ok == (x >= 0))
	}
	assert(a[0] == 0 && a[1] == 7 && a[2] == 7 && a[3] == 0)
	box: Box
	y, z, ok := stale_read(box)
	assert(y.value == 0 && z == 7 && ok && box.value == 0)
}
