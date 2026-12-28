package aoc_2025_day03

import "core:fmt"

main :: proc() {
	sample_text := "987654321111111\n811111111111119\n234234234234278\n818181911112111\n"
	banks, ok := parse_banks(sample_text)
	assert(ok)
	defer free_banks(banks)
	assert(len(banks) == 4)

	// Official part-1 sample: 98 + 89 + 78 + 92 = 357.
	assert(max_joltage_part1(banks[0]) == 98)
	assert(max_joltage_part1(banks[1]) == 89)
	assert(max_joltage_part1(banks[2]) == 78)
	assert(max_joltage_part1(banks[3]) == 92)
	assert(total_part1(banks) == 357)
	fmt.println("day03 official sample part 1:", total_part1(banks))

	// Official part-2 sample: twelve ordered digits per bank, total
	// 987654321111 + 811111111119 + 434234234278 + 888911112111.
	assert(max_joltage_part2(banks[0]) == 987_654_321_111)
	assert(max_joltage_part2(banks[1]) == 811_111_111_119)
	assert(max_joltage_part2(banks[2]) == 434_234_234_278)
	assert(max_joltage_part2(banks[3]) == 888_911_112_111)
	assert(total_part2(banks) == 3_121_910_778_619)
	fmt.println("day03 official sample part 2:", total_part2(banks))

	// Ordered-pair edge cases: the last digit cannot be the first choice,
	// and equal digits are allowed when they occur at distinct positions.
	assert(max_joltage_part1([]int{1, 9, 9}) == 99)
	assert(max_joltage_part1([]int{9, 1, 1}) == 91)
	assert(max_joltage_part1([]int{9, 9}) == 99)

	// Part-2 edges: exactly twelve digits, skipping a smaller leading digit,
	// and retaining all digits when the bank is already twelve digits long.
	assert(max_joltage_part2([]int{1, 2, 3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) == 123_456_789_123)
	assert(max_joltage_part2([]int{1, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9}) == 999_999_999_999)
	assert(max_joltage_part2([]int{9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9}) == 999_999_999_999)
	assert(max_joltage_part2([]int{1, 2, 3}) == 0) // invalid short bank

	empty, empty_ok := parse_banks("")
	assert(empty_ok && len(empty) == 0)
	free_banks(empty)
	bad_storage: [3]int
	_, bad_ok := parse_bank("12x", bad_storage[:])
	assert(!bad_ok)

	fmt.println("day03 edge and parser tests: ok")
}
