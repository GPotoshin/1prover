package places

// What a procedure or a loop doesn't write about a struct stays as it was, without a clause.

Base :: struct { x: int }

Both :: struct { using base: Base, y, z: int }

// @Verif ensures b.y == 3
set_y :: proc(b: ^Both) { b.y = 3 }

set_x_too :: proc(b: ^Both) { b.x = 1; set_y(b) }

// @Verif ensures b.y == 3
set_x_and_y :: proc(b: ^Both) { set_x_too(b) }

// @Verif ensures b.y == 3
set_alias :: proc(b: ^Both) { b.y = 3; p := b; p.z = 9 }

// @Verif ensures b.y == 3
set_alias_2 :: proc(b: ^Both) { b.y = 3; p := &b.z; p^ = 9 }

// @Verif ensures b.y == 3
set_twice :: proc(b: ^Both, n: int) { b.y = 3; if n > 0 && n < 9 { again(b, n) } }

// @Verif ensures b.y == 3
again :: proc(b: ^Both, n: int) { b.z = 1; b.y = 3; if n > 0 && n < 9 { set_twice(b, n - 1) } }


// @Verif ensures result == 7 + 8
right :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_y(&b)
	return b.x + b.z
}

// @Verif ensures result == 7 + 8
right_2 :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_x_and_y(&b)
	return b.z + 7
}

// @Verif requires n >= 0 && n < 5
// @Verif ensures result == 15
loop_right :: proc(n: int) -> int {
	b := Both{base = {7}, z = 8}
	for i in 0..<n do set_y(&b)
	return b.x + b.z
}
