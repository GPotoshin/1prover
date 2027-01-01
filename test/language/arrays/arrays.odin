package arrays

// Slices of arrays, which can be of any size

// @Verif ensures result == (exists i in 0..<len(a) :: a[i] == x)
has :: proc(a: []int, x: int) -> bool {
	for y, i in a do if y == x do return true
	return false
}

// @Verif ensures forall i in 0..<len(a) :: a[i] == x
fill :: proc(a: []int, x: int) {
	for i in 0..<len(a) do a[i] = x
}

// @Verif requires len(to) == len(from) && is_disjoint(to, from)
// @Verif ensures forall i in 0..<len(to) :: to[i] == from[i]
take :: proc(to, from: []int) {
	for i in 0..<len(to) do to[i] = from[i]
}

// @Verif ensures result
found :: proc() -> bool {
	a: [100]int
	a[50] = 3
	return has(a[:], 3)
}

// @Verif ensures !result
not_found :: proc() -> bool {
	a: [100]int
	a[50] = 3
	return has(a[:50], 3)
}

// @Verif ensures result == 7
filled :: proc() -> int {
	a: [100]int
	fill(a[:], 7)
	return a[99]
}

// @Verif ensures result == 7
part_filled :: proc() -> int {
	a: [100]int
	a[3] = 2
	fill(a[10:], 7)
	return a[99] + a[3] - 2
}

// @Verif ensures result == a[5]
of_parameter :: proc(a: [64]int) -> int {
	a := a
	b: [64]int
	take(b[:], a[:])
	return b[5]
}

Buffer :: struct { data: [256]int, count: int }

// @Verif ensures result == (exists i in 0..<256 :: b.data[i] == x)
in_buffer :: proc(b: Buffer, x: int) -> bool {
	b := b
	return has(b.data[:], x)
}

// @Verif requires b != nil
// @Verif ensures result == (exists i in 0..<256 :: b.data[i] == x)
in_buffer_pointer :: proc(b: ^Buffer, x: int) -> bool { return has(b.data[:], x) }

// @Verif ensures result == 4
several :: proc() -> int {
	a: [40]int
	b: [40]int
	b[39] = 4
	take(a[:], b[:])
	return a[39]
}

// @Verif ensures result == 4
small_several :: proc() -> int {
	a: [4]int
	b: [4]int
	b[3] = 4
	take(a[:], b[:])
	return a[3]
}

// @Verif ensures result
part :: proc() -> bool {
	a: [100]int
	a[50] = 3
	return has(a[20:], 3)
}

// @Verif requires len(a) > 50
// @Verif ensures exists i in 0..<len(a) :: a[i] == 3
direct :: proc(a: []int) { a[50] = 3 }
