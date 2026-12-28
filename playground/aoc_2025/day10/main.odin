package aoc_2025_day10

import "core:fmt"

main :: proc() {
	// Official AoC 2025 day 10 sample.  Bit i represents light i.
	m0 := Machine{
		target = 6, // .##.
		light_count = 4,
		buttons = []Button{
			{mask = 8, lights = []int{3}},
			{mask = 10, lights = []int{1, 3}},
			{mask = 4, lights = []int{2}},
			{mask = 12, lights = []int{2, 3}},
			{mask = 5, lights = []int{0, 2}},
			{mask = 3, lights = []int{0, 1}},
		},
		joltage = []int{3, 5, 4, 7},
	}
	m1 := Machine{
		target = 8, // ...#..
		light_count = 6,
		buttons = []Button{
			{mask = 29, lights = []int{0, 2, 3, 4}},
			{mask = 12, lights = []int{2, 3}},
			{mask = 17, lights = []int{0, 4}},
			{mask = 7, lights = []int{0, 1, 2}},
			{mask = 30, lights = []int{1, 2, 3, 4}},
		},
		joltage = []int{7, 5, 12, 7, 2},
	}
	m2 := Machine{
		target = 46, // .###.#
		light_count = 6,
		buttons = []Button{
			{mask = 31, lights = []int{0, 1, 2, 3, 4}},
			{mask = 25, lights = []int{0, 3, 4}},
			{mask = 55, lights = []int{0, 1, 2, 4, 5}},
			{mask = 6, lights = []int{1, 2}},
		},
		joltage = []int{10, 11, 11, 5, 10, 5},
	}
	machines := []Machine{m0, m1, m2}

	assert(min_light_presses(m0) == 2)
	assert(min_light_presses(m1) == 3)
	assert(min_light_presses(m2) == 2)
	assert(part1(machines) == 7)

	assert(min_joltage_presses(m0) == 10)
	assert(min_joltage_presses(m1) == 12)
	assert(min_joltage_presses(m2) == 11)
	assert(part2(machines) == 33)

	// A single button can be pressed repeatedly for joltage, but only its
	// parity matters for indicator lights.
	single := Machine{
		target = 1,
		light_count = 1,
		buttons = []Button{{mask = 1, lights = []int{0}}},
		joltage = []int{5},
	}
	assert(min_light_presses(single) == 1)
	assert(min_joltage_presses(single) == 5)

	// Two counters with two buttons: x0 + x1 = 3 and x1 = 2, so three
	// presses are necessary and sufficient.
	pair := Machine{
		target = 2,
		light_count = 2,
		buttons = []Button{
			{mask = 1, lights = []int{0}},
			{mask = 3, lights = []int{0, 1}},
		},
		joltage = []int{3, 2},
	}
	assert(min_light_presses(pair) == 2)
	assert(min_joltage_presses(pair) == 3)

	// The large-machine BFS fallback does not confuse a reachable target with
	// the subset enumerator's shift limit.
	many_buttons := make([]Button, 21)
	defer delete(many_buttons)
	many_buttons[0].mask = 1
	many := Machine{target = 1, light_count = 1, buttons = many_buttons, joltage = []int{}}
	assert(min_light_presses(many) == 1)

	// Zero is already configured, including when buttons are available.
	zero := Machine{target = 0, light_count = 0, buttons = []Button{}, joltage = []int{}}
	assert(min_light_presses(zero) == 0)
	assert(min_joltage_presses(zero) == 0)
	zero_joltage := Machine{target = 0, light_count = 1, buttons = single.buttons, joltage = []int{0}}
	assert(min_joltage_presses(zero_joltage) == 0)

	// No button can reach a nonzero target, and an out-of-range counter is
	// rejected rather than causing an out-of-bounds write.
	unreachable := Machine{target = 1, light_count = 1, buttons = []Button{}, joltage = []int{1}}
	assert(min_light_presses(unreachable) == -1)
	assert(min_joltage_presses(unreachable) == -1)
	bad_wiring := Machine{
		target = 0,
		light_count = 1,
		buttons = []Button{{mask = 1, lights = []int{1}}},
		joltage = []int{1},
	}
	assert(min_joltage_presses(bad_wiring) == -1)

	fmt.println("day10: all executable tests passed")
}
