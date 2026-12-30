package balance

/*
The same puzzle, but the solution can't look at the weights: it only says which balls go on which side.
*/

Balls :: distinct bit_set[0..<8; u8]

/* @Verif
sum :: pred(balls: []u32, set: Balls) -> Zahl {
	(int(balls[0]) if 0 in set else 0) + (int(balls[1]) if 1 in set else 0) + (int(balls[2]) if 2 in set else 0) + (int(balls[3]) if 3 in set else 0) +
	(int(balls[4]) if 4 in set else 0) + (int(balls[5]) if 5 in set else 0) + (int(balls[6]) if 6 in set else 0) + (int(balls[7]) if 7 in set else 0)
}
*/

/* @Verif
requires weighings > 0 && len(balls) == 8 && left & right == {}
ensures weighings == old(weighings) - 1
ensures result == (.Left if sum(balls, left) > sum(balls, right) else .Right if sum(balls, left) < sum(balls, right) else .Equal)
*/
weigh :: proc(balls: []u32, left, right: Balls) -> Outcome {
	// @Verif ghost weighings = weighings - 1
	weight :: proc(balls: []u32, set: Balls) -> (total: int) {
		for i in 0..<8 do total += int(balls[i]) if i in set else 0
		return
	}
	a, b := weight(balls, left), weight(balls, right)
	return .Left if a > b else .Right if a < b else .Equal
}

/* @Verif
requires weighings >= 1 && len(balls) == 8 && exists b in 0..<8 :: is_lighter(balls, lo, lo + 3, b)
ensures is_lighter(balls, lo, lo + 3, result) && weighings == old(weighings) - 1
*/
solve3_blind :: proc(balls: []u32, lo: int) -> int {
	switch weigh(balls, {lo}, {lo + 1}) {
	case .Right: return lo
	case .Left: return lo + 1
	case .Equal:
	}
	return lo + 2
}

/* @Verif
requires weighings == 2 && len(balls) == 8 && exists b in 0..<8 :: is_lighter(balls, 0, 8, b)
ensures is_lighter(balls, 0, 8, result)
*/
solve8_blind :: proc(balls: []u32) -> int {
	switch weigh(balls, {0, 1, 2}, {3, 4, 5}) {
	case .Right: return solve3_blind(balls, 0)
	case .Left: return solve3_blind(balls, 3)
	case .Equal:
	}
	return 6 if weigh(balls, {6}, {7}) == .Right else 7
}
