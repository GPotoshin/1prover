package balance

/*
Finding the ball with another weight, translated from the Why3 proof "Puzzles with a balance" by Jean-Christophe Filliâtre and
Léon Gondelman: https://toccata.gitlabpages.inria.fr/toccata/gallery/balance.en.html
*/

Outcome :: enum {
	Left, // is heavier
	Equal,
	Right,
}

// @Verif ghost weighings: Nat // how many are still allowed

/* @Verif
requires weighings > 0
ensures weighings == old(weighings) - 1
ensures (result == .Left) == (left > right) && (result == .Right) == (left < right)
*/
balance :: proc(left, right: int) -> Outcome {
	// @Verif ghost weighings = weighings - 1
	return .Left if left > right else .Right if left < right else .Equal
}

/* @Verif
// Between lo and hi the ball at 'lighter' is the only one that is lighter than the others.
is_lighter :: pred(balls: []u32, lo, hi, lighter: int) {
	0 <= lo && lo <= lighter && lighter < hi && hi <= len(balls) &&
	(forall i in lo..<hi, j in lo..<hi :: i != lighter && j != lighter ==> balls[lighter] < balls[i] && balls[i] == balls[j])
}
*/

/* @Verif
requires weighings >= 1 && exists b in 0..<len(balls) :: is_lighter(balls, lo, lo + 3, b)
ensures is_lighter(balls, lo, lo + 3, result) && weighings == old(weighings) - 1
*/
solve3 :: proc(balls: []u32, lo: int) -> int {
	switch balance(int(balls[lo]), int(balls[lo + 1])) {
	case .Right: return lo
	case .Left: return lo + 1
	case .Equal:
	}
	return lo + 2
}

/* @Verif
requires weighings == 2 && exists b in 0..<8 :: is_lighter(balls, 0, 8, b)
ensures is_lighter(balls, 0, 8, result)
*/
solve8 :: proc(balls: []u32) -> int {
	switch balance(int(balls[0]) + int(balls[1]) + int(balls[2]), int(balls[3]) + int(balls[4]) + int(balls[5])) {
	case .Right: return solve3(balls, 0)
	case .Left: return solve3(balls, 3)
	case .Equal:
	}
	return 6 if balance(int(balls[6]), int(balls[7])) == .Right else 7
}

/* @Verif
// All balls but the one at 'odd' have the same weight, and that one is lighter or heavier.
is_odd :: pred(balls: []u32, odd: int, lighter: bool) {
	forall i in 0..<12, j in 0..<12 :: i != odd && j != odd ==> balls[i] == balls[j] && (balls[odd] < balls[i] if lighter else balls[odd] > balls[i])
}
*/

/* @Verif
requires weighings == 3 && len(balls) == 12
requires exists i in 0..<12, lighter: bool :: is_odd(balls, i, lighter)
ensures 0 <= odd && odd < 12 && is_odd(balls, odd, lighter)
*/
solve12 :: proc(balls: []u32) -> (odd: int, lighter: bool) {
	sum :: proc(balls: []u32, a, b, c: int) -> int {
		return int(balls[a]) + int(balls[b]) + int(balls[c])
	}
	switch balance(sum(balls, 0, 1, 2) + int(balls[3]), sum(balls, 4, 5, 6) + int(balls[7])) {
	case .Equal:
		switch balance(int(balls[0]) + int(balls[8]), int(balls[9]) + int(balls[10])) {
		case .Equal: return 11, balance(int(balls[0]), int(balls[11])) != .Right
		case .Right:
			switch balance(int(balls[9]), int(balls[10])) {
			case .Equal: return 8, true
			case .Right: return 10, false
			case .Left: return 9, false
			}
		case .Left:
			switch balance(int(balls[9]), int(balls[10])) {
			case .Equal: return 8, false
			case .Right: return 9, true
			case .Left: return 10, true
			}
		}
	case .Right:
		switch balance(sum(balls, 0, 1, 4), sum(balls, 2, 5, 8)) {
		case .Equal:
			switch balance(int(balls[6]), int(balls[7])) {
			case .Equal: return 3, true
			case .Right: return 7, false
			case .Left: return 6, false
			}
		case .Right:
			switch balance(int(balls[0]), int(balls[1])) {
			case .Equal: return 5, false
			case .Right: return 0, true
			case .Left: return 1, true
			}
		case .Left:
			if balance(int(balls[4]), int(balls[8])) == .Equal do return 2, true
			return 4, false
		}
	case .Left:
		switch balance(sum(balls, 0, 1, 4), sum(balls, 2, 5, 8)) {
		case .Equal:
			switch balance(int(balls[6]), int(balls[7])) {
			case .Equal: return 3, false
			case .Right: return 6, true
			case .Left: return 7, true
			}
		case .Right:
			switch balance(int(balls[2]), int(balls[5])) {
			case .Equal: return 4, true
			case .Right: return 5, false
			case .Left: return 2, false
			}
		case .Left:
			switch balance(int(balls[0]), int(balls[1])) {
			case .Equal: return 5, true
			case .Right: return 1, false
			case .Left: return 0, false
			}
		}
	}
	return
}
