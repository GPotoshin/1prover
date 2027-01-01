package advent

// Two fighters hit each other in turns until one of them has no points left. The first one begins.

Fighter :: struct {
	points, damage, armor: int,
}

/* @Verif
hurts :: func(a, b: Fighter) -> int { max(1, a.damage - b.armor) }
rounds_to_win :: func(a, b: Fighter) -> int { (b.points + hurts(a, b) - 1) / hurts(a, b) }
is_fighter :: pred(f: Fighter) { 0 < f.points && f.points <= 1_000_000_000 && 0 <= f.damage && f.damage <= 1_000_000_000 && 0 <= f.armor && f.armor <= 1_000_000_000 }
*/

// @Verif requires is_fighter(a) && is_fighter(b)
// @Verif ensures result == (rounds_to_win(a, b) <= rounds_to_win(b, a))
first_wins :: proc(a, b: Fighter) -> bool {
	a, b := a, b
	for {
		b.points -= max(1, a.damage - b.armor)
		if b.points <= 0 do return true
		a.points -= max(1, b.damage - a.armor)
		if a.points <= 0 do return false
	}
}
