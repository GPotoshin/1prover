#+feature using-stmt
package places

Player :: struct {
	using position: Point,
	health: int,
}

// @Verif ensures result == {{1, 7}, 3}
promoted :: proc() -> Player {
	p := Player{{1, 2}, 3}
	p.y = 7
	return p
}

// @Verif ensures result == p.y
promoted_in_a_clause :: proc(p: Player) -> int { return p.position.y }

// @Verif requires p.x < 1000
// @Verif ensures p.x == old(p.x) + 1 && p.y == old(p.y)
step :: proc(p: ^Point) {
	using p
	x += 1
}

// @Verif ensures result == v.x
fields_with_names :: proc(v: Point) -> int {
	using v
	return x
}

// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == Point{n, 8}
in_a_loop :: proc(n: int) -> Point {
	v := Point{0, 8}
	using v
	// @Verif invariant v.x == i && v.y == 8
	for i in 0..<n do x += 1
	return v
}

Side :: enum { Left, Right }

// @Verif ensures result == .Right
members :: proc() -> Side {
	using Side
	return Right
}
