package balance

import "core:fmt"

// The Why3 example balance, "Puzzles with a balance": the one ball of another weight is found among 3, 8 or 12 by
// weighing groups of them. Outcome.Left means the left pan went down.
// odin run test/toccata/balance
main :: proc() {
	assert(balance(10, 10) == .Equal)
	assert(balance(11, 10) == .Left) // the left pan is heavier
	assert(balance(9, 10) == .Right) // and here it is the right one

	// Three balls, one lighter: two weighings at most, of one against another.
	last := [?]u32{10, 10, 4}
	first := [?]u32{4, 10, 10}
	middle := [?]u32{10, 4, 10}
	fmt.println("solve3:", solve3(last[:], 0), solve3(first[:], 0), solve3(middle[:], 0))
	assert(solve3(last[:], 0) == 2) // the two on the pans are equal
	assert(solve3(first[:], 0) == 0)
	assert(solve3(middle[:], 0) == 1)

	// Eight balls: 0 1 2 against 3 4 5, then either three of them or 6 against 7.
	light_1 := [?]u32{10, 4, 10, 10, 10, 10, 10, 10}
	light_4 := [?]u32{10, 10, 10, 10, 4, 10, 10, 10}
	light_7 := [?]u32{10, 10, 10, 10, 10, 10, 10, 4}
	assert(solve8(light_1[:]) == 1)
	assert(solve8(light_4[:]) == 4)
	assert(solve8(light_7[:]) == 7) // the pans of the first weighing balance, so it is 6 or 7

	// Twelve balls, in three weighings, and the ball can be lighter or heavier.
	twelve := [12]u32{10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10}
	light := twelve
	light[11] = 9
	odd, lighter := solve12(light[:])
	fmt.println("solve12, 11 lighter:", odd, lighter)
	assert(odd == 11 && lighter)

	heavy := twelve
	heavy[0] = 11
	odd, lighter = solve12(heavy[:])
	fmt.println("solve12, 0 heavier:", odd, lighter)
	assert(odd == 0 && !lighter)

	heavy = twelve
	heavy[6] = 13
	odd, lighter = solve12(heavy[:])
	assert(odd == 6 && !lighter)

	// no_cheating.odin: the same, but the solution only says which balls go on which pan.
	assert(weigh(light_7[:], {0, 1, 2}, {3, 4, 5}) == .Equal)
	assert(weigh(light_7[:], {7}, {0}) == .Right) // 7 is the lighter one, so the right pan goes down
	assert(solve8_blind(light_7[:]) == 7)
	assert(solve3_blind(last[:], 0) == 2)
	fmt.println("balance: 12 balls in three weighings, and the same in nobody-looks-at-the-weights form")
}
