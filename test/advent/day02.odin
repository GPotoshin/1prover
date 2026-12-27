package advent

// Wrapping paper and ribbon for boxes.

Box :: struct { l, w, h: int }

/* @Verif
area :: pred(b: Box, side: int) -> Zahl { Zahl(b.l) * b.w if side == 0 else Zahl(b.w) * b.h if side == 1 else Zahl(b.h) * b.l }
*/

// The paper for the surface and once more the smallest side
// @Verif requires b.l in 0..=1_000_000_000 && b.w in 0..=1_000_000_000 && b.h in 0..=1_000_000_000
// @Verif ensures result == 2 * (area(b, 0) + area(b, 1) + area(b, 2)) + min(area(b, 0), area(b, 1), area(b, 2))
paper :: proc(b: Box) -> int {
	x, y, z := b.l * b.w, b.w * b.h, b.h * b.l
	return 2 * (x + y + z) + min(x, y, z)
}
