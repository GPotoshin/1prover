package main

import "core:testing"

@(test)
what_is_put_back_is_as_before :: proc(t: ^testing.T) {
	Inner :: struct { names: map[string]int }
	Outer :: struct { number: int, inner: Inner, seen: map[int]bool, list: [dynamic]int }
	context.allocator = context.temp_allocator
	now: Outer
	for i in 0..<7 do now.seen[i] = true
	now.inner.names["a"] = 1
	append(&now.list, 1, 2, 3)
	before := now
	own_storage(&now, Outer)
	for i in 7..<12 do now.seen[i] = true
	now.inner.names["a"], now.inner.names["b"] = 2, 3
	resize(&now.list, 1)
	append(&now.list, 7, 8, 9)
	now.list[0] = 6
	now = before
	testing.expect(t, 9 not_in now.seen && 3 in now.seen && len(now.seen) == 7)
	testing.expect(t, now.inner.names["a"] == 1 && "b" not_in now.inner.names)
	testing.expect(t, len(now.list) == 3 && now.list[0] == 1 && now.list[1] == 2 && now.list[2] == 3)
	for i in 20..<60 do now.seen[i] = true // this was endless, or the end of the program
	count := 0
	for _ in now.seen do count += 1
	testing.expect_value(t, count, 47)
}

@(test)
a_row_outlives_its_package :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator
	bytes: [64]u8
	at := 0
	text :: proc(bytes: []u8, at: ^int, text: string) -> string {
		copy(bytes[at^:], text)
		at^ += len(text)
		return string(bytes[at^-len(text):at^])
	}
	notes := [2]string{text(bytes[:], &at, "a note"), text(bytes[:], &at, "and one more")}
	conditions := [1]string{text(bytes[:], &at, "trusting f")}
	rows: [dynamic]Reported_Theorem
	row := Reported_Theorem{name = text(bytes[:], &at, "sort"), file = text(bytes[:], &at, "a.odin"), notes = notes[:], conditions = conditions[:]}
	row.reason = row.notes[0]
	add_row(&rows, row, context.temp_allocator)
	for &b in bytes do b = '?'
	notes, conditions = {}, {}
	for i in 0..<40 do add_row(&rows, {line = i}, context.temp_allocator) // they move
	testing.expect(t, rows[0].name == "sort" && rows[0].file == "a.odin" && rows[0].reason == "a note")
	testing.expect(t, rows[0].notes[0] == "a note" && rows[0].notes[1] == "and one more" && rows[0].conditions[0] == "trusting f")
	testing.expect(t, len(rows) == 41 && rows[40].line == 39 && rows[1].notes == nil)
}
