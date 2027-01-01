#+feature dynamic-literals using-stmt
package wrong_places

// In each of these a variable is changed by another name for it, and the clause says that it isn't.
// A proof of any of them is a mistake in places.odin.

Point :: struct { x, y: int }

// @Verif ensures result == 1
pointer_wrong :: proc() -> int { x := 1; p := &x; p^ = 2; return x }

// @Verif ensures result == 1
second_pointer_wrong :: proc() -> int { x := 1; p := &x; q := p; q^ = 2; return x }

// @Verif ensures result == 1
pointer_to_a_field_wrong :: proc() -> int { v := Point{1, 1}; p := &v; q := &p.y; q^ = 2; return v.y }

// @Verif requires 0 <= i && i < 4
// @Verif ensures result == 0
pointer_to_an_element_wrong :: proc(i: int) -> int { a: [4]int; p := &a[i]; p^ = 2; return a[2] }

// @Verif ensures result == 1
one_of_two_wrong :: proc(b: bool) -> int { x, y := 1, 1; p := &x; if b do p = &y; p^ = 2; return x }

// The memory behind p has no name, and a loop has to forget what was in there.
// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 0
new_in_a_loop_wrong :: proc(n: int) -> int { p := new(int); for _ in 0..<n do p^ += 1; return p^ }

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 3
shadow_in_a_loop_wrong :: proc(n: int) -> int {
	x := 3
	p := &x
	{
		x := 50
		for _ in 0..<n do p^ += 1
		x += 1
	}
	return x
}

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 0
part_in_a_loop_wrong :: proc(n: int) -> int { a: [100]int; s := a[0:]; for i in 0..<n do s[i] = 1; return a[0] }

// @Verif ensures result == 2
part_wrong :: proc() -> int { a := [3]int{1, 2, 3}; s := a[1:]; s[0] = 9; return a[1] }

// @Verif ensures result == 1
reference_wrong :: proc() -> int { a := [2]int{1, 2}; for &x in a do x += 1; return a[0] }

add_one :: proc(p: ^int) { add_two(p); p^ -= 1 }
add_two :: proc(p: ^int) { p^ += 2 }

// @Verif ensures result == 1
call_wrong :: proc() -> int { x := 1; add_one(&x); return x }

f1 :: proc(p: ^int) { f2(p) }
f2 :: proc(p: ^int) { f3(p) }
f3 :: proc(p: ^int) { f4(p) }
f4 :: proc(p: ^int) { f5(p) }
f5 :: proc(p: ^int) { f6(p) }
f6 :: proc(p: ^int) { f7(p) }
f7 :: proc(p: ^int) { p^ += 1 }

// Seven calls away from here it is changed.
// @Verif ensures result == 1
far_away_wrong :: proc() -> int { x := 1; f1(&x); return x }

move :: proc(p: ^Point) { using p; x += 1 }

// @Verif ensures result == 1
using_wrong :: proc() -> int { v := Point{1, 2}; move(&v); return v.x }

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 0
using_in_a_loop_wrong :: proc(n: int) -> int { v: Point; for _ in 0..<n { using v; x += 1 }; return v.x }

// Odin asks for the length in every round, so this goes on after the second one.
// @Verif ensures result == 2
longer_in_a_loop_wrong :: proc() -> int {
	a: [dynamic]int
	append(&a, 1, 2)
	count := 0
	for x in a {
		if len(a) < 5 do append(&a, x)
		count += 1
	}
	return count
}

// @Verif ensures result == 5
defer_wrong :: proc() -> int { x := 1; defer x = 5; return x }

// @Verif ensures result == 1
defer_in_a_block_wrong :: proc() -> int { x := 1; { p := &x; defer p^ = 5 }; return x }

// @Verif ensures result == 2
same_key_wrong :: proc() -> int { m := map[int]int{1 = 1}; m[1] = 2; return len(m) }

// @Verif ensures result == 1
keys_of_a_loop_wrong :: proc() -> int { m := map[int]int{1 = 1}; for _, &v in m do v = 2; return m[1] }

// @Verif ensures result
// @Verif requires len(m) > 0
cleared_wrong :: proc(m: ^map[int]int) -> bool { clear(m); return len(m) > 0 }

// An empty map isn't nil.
// @Verif ensures result
empty_is_nil_wrong :: proc() -> bool { m := map[int]int{1 = 1}; delete_key(&m, 1); return m == nil }
