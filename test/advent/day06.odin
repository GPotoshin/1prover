package advent

// A grid of lights, and instructions for rectangles in it.

SIDE :: 1000

Action :: enum { Off, On, Toggle }

Instruction :: struct {
	action: Action,
	x0, y0, x1, y1: int, // both corners are inside
}

// @Verif is_inside :: pred(i: Instruction, x, y: int) { i.x0 <= x && x <= i.x1 && i.y0 <= y && y <= i.y1 }

after :: proc(action: Action, is_on: bool) -> bool {
	switch action {
	case .Off: return false
	case .On: return true
	case .Toggle:
	}
	return !is_on
}

// @Verif requires len(lights) == SIDE * SIDE && 0 <= i.x0 && i.x1 < SIDE && 0 <= i.y0 && i.y1 < SIDE
// @Verif ensures forall x in 0..<SIDE, y in 0..<SIDE :: lights[y * SIDE + x] == (after(i.action, old(lights)[y * SIDE + x]) if is_inside(i, x, y) else old(lights)[y * SIDE + x])
follow :: proc(lights: []bool, i: Instruction) {
	for y in i.y0..=i.y1 do for x in i.x0..=i.x1 {
		lights[y * SIDE + x] = after(i.action, lights[y * SIDE + x])
	}
}

// @Verif how_many :: pred(lights: []bool, n: int) -> int { 0 if n <= 0 else how_many(lights, n - 1) + (1 if lights[n - 1] else 0) }

// @Verif ensures result == how_many(lights, len(lights))
count_lights :: proc(lights: []bool) -> int {
	count := 0
	for is_on in lights do if is_on do count += 1
	return count
}
