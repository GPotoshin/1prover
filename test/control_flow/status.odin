package control_flow

Status :: enum { None, Failed }
Union_Status :: union { int, string }
Failure :: struct { code: int }

// @Verif ensures (status == .None) == (x >= 0)
// @Verif ensures status == .None ==> value == x + 1
enum_present :: proc(x: int) -> (value: int, status: Status) {
	if x >= 0 do return x + 1, .None
	return 0, .Failed
}

// @Verif ensures result == (x + 1 if x >= 0 else 7)
enum_else :: proc(x: int) -> int { return enum_present(x) or_else 7 }

// @Verif ensures (status == .None) == (x >= 0)
// @Verif ensures status == .None ==> value == x + 1
// @Verif ensures status != .None ==> value == 0
enum_return :: proc(x: int) -> (value: int, status: Status) {
	value = enum_present(x) or_return
	return value, .None
}

// @Verif ensures (status == nil) == (x >= 0)
// @Verif ensures status == nil ==> value == x + 1
union_present :: proc(x: int) -> (value: int, status: Union_Status) {
	if x >= 0 do return x + 1, nil
	return 0, 1
}

// @Verif ensures result == (x + 1 if x >= 0 else 7)
union_else :: proc(x: int) -> int { return union_present(x) or_else 7 }

// @Verif ensures (status == nil) == (x >= 0)
// @Verif ensures status == nil ==> value == x + 1
// @Verif ensures status != nil ==> value == 0
union_return :: proc(x: int) -> (value: int, status: Union_Status) {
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

// @Verif requires failure != nil
// @Verif ensures result == (x + 1 if x >= 0 else 7)
pointer_else :: proc(x: int, failure: ^Failure) -> int { return pointer_present(x, failure) or_else 7 }

// @Verif requires failure != nil
// @Verif ensures (status == nil) == (x >= 0)
// @Verif ensures status == nil ==> value == x + 1
// @Verif ensures status != nil ==> value == 0
pointer_return :: proc(x: int, failure: ^Failure) -> (value: int, status: ^Failure) {
	value = pointer_present(x, failure) or_return
	return value, nil
}

// Two operators in one statement keep their order: the division is reached only after both calls succeed.
// @Verif ensures ok == (x >= 0 && y >= 0)
// @Verif ensures ok ==> value == (x + 1) / (y + 1)
// @Verif ensures !ok ==> value == 0
ordered :: proc(x, y: int) -> (value: int, ok: bool) {
	value = (present(x) or_return) / (present(y) or_return)
	return value, true
}

check_status :: proc() {
	failure: Failure
	for x in -2..=2 {
		assert(enum_else(x) == (x + 1 if x >= 0 else 7))
		value, status := enum_return(x)
		assert(status == (.None if x >= 0 else .Failed))
		if x >= 0 do assert(value == x + 1)
		assert(union_else(x) == (x + 1 if x >= 0 else 7))
		union_value, union_status := union_return(x)
		assert((union_status == nil) == (x >= 0))
		if x >= 0 do assert(union_value == x + 1)
		assert(pointer_else(x, &failure) == (x + 1 if x >= 0 else 7))
		pointer_value, pointer_status := pointer_return(x, &failure)
		assert((pointer_status == nil) == (x >= 0))
		if x >= 0 do assert(pointer_value == x + 1)
		for y in -2..=2 {
			ordered_value, ok := ordered(x, y)
			assert(ok == (x >= 0 && y >= 0))
			if ok do assert(ordered_value == (x + 1) / (y + 1))
			else do assert(ordered_value == 0)
		}
	}
}
