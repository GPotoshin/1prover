package places

// Here something writes the field: with another name for it, in another procedure, or because of 'using'.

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

// @Verif requires n >= 0 && n < 5
// @Verif ensures result == 0
promoted_wrong :: proc(n: int) -> int {
	b: Both
	for i in 0..<n do b.x = 1
	return b.x
}

// @Verif ensures result == 7
call_wrong :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_x_and_y(&b)
	return b.x
}

// @Verif ensures result == 8
alias_wrong :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_alias(&b)
	return b.z
}

// @Verif ensures result == 8
alias_2_wrong :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_alias_2(&b)
	return b.z
}

// @Verif ensures result == 8
twice_wrong :: proc() -> int {
	b := Both{base = {7}, z = 8}
	set_twice(&b, 2)
	return b.z
}

// @Verif requires n >= 0 && n < 5
// @Verif ensures result == 7
loop_wrong :: proc(n: int) -> int {
	b := Both{base = {7}, z = 8}
	for i in 0..<n do set_x_and_y(&b)
	return b.x
}

// @Verif requires n >= 0 && n < 5
// @Verif ensures result == 8
loop_alias_wrong :: proc(n: int) -> int {
	b := Both{base = {7}, z = 8}
	p := &b
	for i in 0..<n { q := p; q.z = 1 }
	return b.z
}
