package collection_guards

// @Verif ensures result0 == p.left && result1 == p.right
unpack :: proc(p: Pair) -> (Offset, Offset) {
	return p.left, p.right
}

// @Verif ensures result0 == 0 && result1 == Offset(x)
partial :: proc(x: i64) -> (Offset, Offset) {
	return unpack({right = Offset(x)})
}

// @Verif ensures result == x
omitted_wrong :: proc(x: Offset) -> Offset {
	left, _ := unpack({right = x})
	return left
}

/* @Verif
requires len(dst) > 0 && 1 < end && end <= 4
ensures result == min(len(dst), end - 1)
ensures dst[0] == src[1]
ensures forall j in result..<len(dst) :: dst[j] == old(dst[j])
*/
window :: proc(dst: []u8, src: [4]u8, end: int) -> int {
	buf := src
	return copy(dst, buf[1:end])
}

// @Verif ensures result >= 0
bad_window :: proc(dst: []u8, src: [4]u8, end: int) -> int {
	buf := src
	return copy(dst, buf[:end])
}

// @Verif ensures result == len(a)
measure :: proc(a: []u8) -> int {
	return len(a)
}

// @Verif ensures result == 2
read_part :: proc(a: [4]u8) -> int {
	buf := a
	return measure(buf[1:3])
}

// @Verif requires len(a) > 0
// @Verif ensures a[0] == 9
write :: proc(a: []u8) {
	a[0] = 9
}

// @Verif ensures true
no_write_through_snapshot :: proc(a: [4]u8) {
	buf := a
	write(buf[1:3])
}

// @Verif requires len(s) > 0
// @Verif ensures result == s[0]
unit :: proc(s: string16) -> u16 {
	return s[0]
}

// @Verif ensures true
empty_read :: proc(s: string16) -> u16 {
	return s[0]
}

// @Verif ensures res_1 == x
misspelled :: proc(x: int) -> (int, bool) {
	return x, true
}

main :: proc() {
	x, y := partial(-7)
	assert(x == 0 && y == -7)
	dst: [4]u8 = {7, 7, 7, 7}
	src := [4]u8{1, 2, 3, 4}
	assert(window(dst[:], src, 3) == 2)
	assert(dst == [4]u8{2, 3, 7, 7})
	assert(read_part(src) == 2)
	assert(unit("A") == 65)
}
