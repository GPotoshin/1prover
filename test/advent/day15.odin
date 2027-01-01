package advent

// The best cookie from 100 spoons of 3 ingredients. What one spoon adds to the 2 properties can be negative.

Ingredient :: struct {
	taste, texture: int,
}

/* @Verif
@(opaque)
score :: func(all: [3]Ingredient, a, b, c: Zahl) -> Zahl {
	max(0, a * all[0].taste + b * all[1].taste + c * all[2].taste) * max(0, a * all[0].texture + b * all[1].texture + c * all[2].texture)
}

are_small :: pred(all: [3]Ingredient) {
	forall i in 0..<3 :: -1_000_000 <= all[i].taste && all[i].taste <= 1_000_000 && -1_000_000 <= all[i].texture && all[i].texture <= 1_000_000
}

small_product :: lemma(n, x: Zahl) {
	requires 0 <= n && n <= 100 && -1_000_000 <= x && x <= 1_000_000
	ensures -100_000_000 <= n * x && n * x <= 100_000_000
}
*/

// @Verif requires are_small(all)
// @Verif ensures forall a in 0..=100, b in 0..=100 - a :: score(all, a, b, 100 - a - b) <= result
// @Verif ensures result == 0 || exists a in 0..=100, b in 0..=100 - a :: score(all, a, b, 100 - a - b) == result
best_cookie :: proc(all: [3]Ingredient) -> int {
	best := 0
	for a in 0..=100 {
		for b in 0..=100 - a do best = max(best, cookie(all, a, b, 100 - a - b))
	}
	return best
}

// @Verif requires are_small(all) && 0 <= a && a <= 100 && 0 <= b && b <= 100 && 0 <= c && c <= 100
// @Verif ensures result == score(all, a, b, c)
cookie :: proc(all: [3]Ingredient, a, b, c: int) -> int {
	/* @Verif
	*/
	return weighted(a, all[0].taste, b, all[1].taste, c, all[2].taste) * weighted(a, all[0].texture, b, all[1].texture, c, all[2].texture)
}

weighted :: proc(a, x, b, y, c, z: int) -> int { return max(0, a * x + b * y + c * z) }
