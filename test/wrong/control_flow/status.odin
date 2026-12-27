package wrong

Status :: enum { None, Failed }
Union_Status :: union { int, string }
Failure :: struct { code: int }

// @Verif ensures (status == .None) == (x >= 0)
// @Verif ensures status == .None ==> value == x + 1
enum_present :: proc(x: int) -> (value: int, status: Status) {
	if x >= 0 do return x + 1, .None
	return 0, .Failed
}

// False at x = 0: nil means success here too, so the result is 1.
// @Verif ensures result == (x + 1 if x > 0 else 7)
enum_else_wrong :: proc(x: int) -> int { return enum_present(x) or_else 7 }

// False at x = 0: the zero enum member means success.
// @Verif ensures (status == .None) == (x < 0)
enum_return_wrong :: proc(x: int) -> (value: int, status: Status) {
	value = enum_present(x) or_return
	return value, .None
}

// @Verif ensures (status == nil) == (x >= 0)
// @Verif ensures status == nil ==> value == x + 1
union_present :: proc(x: int) -> (value: int, status: Union_Status) {
	if x >= 0 do return x + 1, nil
	return 0, 1
}

// False at x = 0: a nil union means success, so the result is 1.
// @Verif ensures result == (x + 1 if x > 0 else 7)
union_else_wrong :: proc(x: int) -> int { return union_present(x) or_else 7 }

// False at x = 0: the returned union is nil.
// @Verif ensures (status == nil) == (x < 0)
union_return_wrong :: proc(x: int) -> (value: int, status: Union_Status) {
	value = union_present(x) or_return
	return value, nil
}

// @Verif requires failure != nil
// @Verif ensures (status == nil) == (x >= 0)
// @Verif ensures status == nil ==> value == x + 1
pointer_present :: proc(x: int, failure: ^Failure) -> (value: int, status: ^Failure) {
	if x >= 0 do return x + 1, nil
	return 0, failure
}

// False at x = 0: a nil pointer means success, so the result is 1.
// @Verif requires failure != nil
// @Verif ensures result == (x + 1 if x > 0 else 7)
pointer_else_wrong :: proc(x: int, failure: ^Failure) -> int { return pointer_present(x, failure) or_else 7 }

// False at x = 0: the returned pointer is nil.
// @Verif requires failure != nil
// @Verif ensures (status == nil) == (x < 0)
pointer_return_wrong :: proc(x: int, failure: ^Failure) -> (value: int, status: ^Failure) {
	value = pointer_present(x, failure) or_return
	return value, nil
}

// False at x = -1, y = 0: the first call fails, so ok is false although the second input is nonnegative.
// @Verif ensures ok == (x >= 0 || y >= 0)
ordered_wrong :: proc(x, y: int) -> (value: int, ok: bool) {
	value = (present(x) or_return) / (present(y) or_return)
	return value, true
}

Box :: struct { value: int }

mutate :: proc(x: ^Box) -> (value: int, ok: bool) {
	x.value = 99
	return 7, true
}

// False for a zero input: Odin reads y before mutate(&x), so y.value is 0, not 99.
// @Verif ensures y.value == 99 && z == 7 && ok
stale_read_wrong :: proc(input: Box) -> (y: Box, z: int, ok: bool) {
	x := input
	y, z = x, mutate(&x) or_return
	return y, z, true
}

check_status_wrong :: proc() {
	failure: Failure
	for x in -2..=2 {
		assert(enum_else_wrong(x) == (x + 1 if x >= 0 else 7))
		_, status := enum_return_wrong(x)
		assert((status == .None) == (x >= 0))
		assert(union_else_wrong(x) == (x + 1 if x >= 0 else 7))
		_, union_status := union_return_wrong(x)
		assert((union_status == nil) == (x >= 0))
		assert(pointer_else_wrong(x, &failure) == (x + 1 if x >= 0 else 7))
		_, pointer_status := pointer_return_wrong(x, &failure)
		assert((pointer_status == nil) == (x >= 0))
		for y in -2..=2 {
			ordered_value, ok := ordered_wrong(x, y)
			assert(ok == (x >= 0 && y >= 0))
			if ok do assert(ordered_value == (x + 1) / (y + 1))
			else do assert(ordered_value == 0)
		}
	}
	box: Box
	y, z, ok := stale_read_wrong(box)
	assert(y.value == 0 && z == 7 && ok && box.value == 0)
}
