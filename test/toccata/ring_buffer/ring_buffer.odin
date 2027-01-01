package ring_buffer

// A queue in a slice of a fixed size: 'count' elements beginning at 'first', and after the last place it goes on with place 0.
// Problem 3 of the VSTTE 2012 competition.
Ring :: struct { first, count: int }

/* @Verif
is_valid :: pred(data: []$T, r: Ring) -> bool { 0 <= r.first && r.first < len(data) && 0 <= r.count && r.count <= len(data) }
place :: func(data: []$T, r: Ring, i: Zahl) -> Zahl { r.first + i if r.first + i < len(data) else r.first + i - len(data) }
*/

// @Verif requires is_valid(data, r^) && r.count < len(data)
// @Verif ensures is_valid(data, r^) && r.count == old(r.count) + 1 && data[place(data, r^, old(r.count))] == x
// @Verif ensures forall i in 0..<old(r.count) :: data[place(data, r^, i)] == old(data[place(data, r^, i)])
push :: proc(data: []$T, r: ^Ring, x: T) {
	i := r.first + r.count
	data[i - len(data) if i >= len(data) else i] = x
	r.count += 1
}

// @Verif requires is_valid(data, r^) && r.count > 0
// @Verif ensures result == data[old(r.first)] && is_valid(data, r^) && r.count == old(r.count) - 1
// @Verif ensures forall i in 0..<r.count :: data[place(data, r^, i)] == data[place(data, old(r^), i + 1)]
pop :: proc(data: []$T, r: ^Ring) -> T {
	x := data[r.first]
	r.first = 0 if r.first + 1 == len(data) else r.first + 1
	r.count -= 1
	return x
}

// @Verif ensures true
harness :: proc(x, y, z: int) {
	data := make([]int, 2)
	r: Ring
	push(data, &r, x)
	push(data, &r, y)
	assert(pop(data, &r) == x)
	push(data, &r, z)
	assert(pop(data, &r) == y)
	assert(pop(data, &r) == z && r.count == 0)
}
