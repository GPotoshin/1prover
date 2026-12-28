package aoc_2025_day07

import "core:fmt"

main :: proc() {
	sample := []string{
		`.......S.......`,
		`...............`,
		`.......^.......`,
		`...............`,
		`......^.^......`,
		`...............`,
		`.....^.^.^.....`,
		`...............`,
		`....^.^...^....`,
		`...............`,
		`...^.^...^.^...`,
		`...............`,
		`..^...^.....^..`,
		`...............`,
		`.^.^.^.^.^...^.`,
		`...............`,
	}
	splits, timelines, ok := solve(sample)
	assert(ok)
	assert(splits == 21)
	assert(timelines == 40)

	// No splitter means one timeline and no split.
	plain := []string{`..S..`, `.....`, `.....`}
	splits, timelines, ok = solve(plain)
	assert(ok && splits == 0 && timelines == 1)

	// One splitter produces two timelines.
	one := []string{`..S..`, `..^..`, `.....`}
	splits, timelines, ok = solve(one)
	assert(ok && splits == 1 && timelines == 2)

	// Two splitters converge on the middle column. Part 1 merges those
	// beams, while Part 2 retains both histories: 4 splits but 6 timelines.
	converging := []string{
		`..S..`,
		`..^..`,
		`.^.^.`,
		`..^..`,
		`.....`,
	}
	splits, timelines, ok = solve(converging)
	assert(ok && splits == 4 && timelines == 6)

	// The bounded summation helper also covers empty and zero-containing input.
	assert(sum_counts([]int{}) == 0)
	assert(sum_counts([]int{0, 2, 0, 3}) == 5)
	assert(count_row_splits([]bool{true, false, true}, `^.^`) == 2)

	splits, timelines, ok = solve([]string{})
	assert(!ok)
	splits, timelines, ok = solve([]string{`..S..`, `.....`, `...`})
	assert(!ok)
	splits, timelines, ok = solve([]string{`.....`, `.....`})
	assert(!ok)
	splits, timelines, ok = solve([]string{`..S..`, `..S..`})
	assert(!ok)

	fmt.println("aoc_2025_day07: sample and edge tests passed")
}
