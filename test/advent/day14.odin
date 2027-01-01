package advent

// Reindeer fly for some seconds and then rest for some. How far do they get?

Reindeer :: struct {
	speed, flying, resting: int,
}

/* @Verif
way :: func(r: Reindeer, seconds: int) -> int {
	0 if seconds <= 0 else way(r, seconds - 1) + (r.speed if (seconds - 1) % (r.flying + r.resting) < r.flying else 0)
}
is_usual :: pred(r: Reindeer) { 0 <= r.speed && r.speed <= 1_000_000_000 && 0 < r.flying && r.flying <= 1_000_000_000 && 0 <= r.resting && r.resting <= 1_000_000_000 }
*/

// second by second
// @Verif requires is_usual(r) && 0 <= seconds && seconds <= 1_000_000_000
// @Verif ensures result == way(r, seconds) && 0 <= result && result <= 1_000_000_000 * seconds
way_step_by_step :: proc(r: Reindeer, seconds: int) -> int {
	distance := 0
	for second in 0..<seconds do if second % (r.flying + r.resting) < r.flying do distance += r.speed
	return distance
}

// The best one of all
// @Verif requires len(all) > 0 && 0 <= seconds && seconds <= 1_000_000_000 && forall i in 0..<len(all) :: is_usual(all[i])
// @Verif ensures (exists i in 0..<len(all) :: result == way(all[i], seconds)) && forall i in 0..<len(all) :: way(all[i], seconds) <= result
winning_way :: proc(all: []Reindeer, seconds: int) -> int {
	best := way_step_by_step(all[0], seconds)
	// @Verif invariant exists j in 0..<i :: best == way(all[j], seconds)
	// @Verif invariant forall j in 0..<i :: way(all[j], seconds) <= best
	for i in 1..<len(all) do best = max(best, way_step_by_step(all[i], seconds))
	return best
}
