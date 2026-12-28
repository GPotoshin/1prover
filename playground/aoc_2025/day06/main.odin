package aoc_2025_day06

import "core:fmt"

main :: proc() {
	// The mathematical cores are checked independently of text parsing.
	assert(sum_numbers([]int{123, 45, 6}) == 174)
	assert(product_numbers([]int{123, 45, 6}) == 33210)
	assert(eval_numbers([]int{328, 64, 98}, false) == 490)
	assert(eval_numbers([]int{51, 387, 215}, true) == 4243455)

	sample_text := "123 328  51 64 \n 45 64  387 23 \n  6 98  215 314\n*   +   *   +  \n"
	part1_result, part1_ok := part1(sample_text)
	assert(part1_ok)
	assert(part1_result == 4277556)
	part2_result, part2_ok := part2(sample_text)
	assert(part2_ok)
	assert(part2_result == 3263827)

	// Check each decoded Part 2 block, not just their sum.
	sample_rows := []string{
		"123 328  51 64 ",
		" 45 64  387 23 ",
		"  6 98  215 314",
		"*   +   *   +  ",
	}
	block0, block0_ok := eval_block(sample_rows, 0, 2)
	block1, block1_ok := eval_block(sample_rows, 4, 6)
	block2, block2_ok := eval_block(sample_rows, 8, 10)
	block3, block3_ok := eval_block(sample_rows, 12, 14)
	assert(block0_ok && block0 == 8544)       // 356 * 24 * 1
	assert(block1_ok && block1 == 625)        // 8 + 248 + 369
	assert(block2_ok && block2 == 3253600)    // 175 * 581 * 32
	assert(block3_ok && block3 == 1058)       // 4 + 431 + 623

	// A single character column is a multi-digit Part 2 number, while Part 1
	// still sees separate whitespace-separated numbers.
	one_p1, one_p1_ok := part1("7\n8\n+\n")
	one_p2, one_p2_ok := part2("7\n8\n+\n")
	assert(one_p1_ok && one_p1 == 15)
	assert(one_p2_ok && one_p2 == 78)

	aligned_p1, aligned_p1_ok := part1("12\n34\n+\n")
	aligned_p2, aligned_p2_ok := part2("12\n34\n+\n")
	assert(aligned_p1_ok && aligned_p1 == 46)
	assert(aligned_p2_ok && aligned_p2 == 37) // 24 + 13

	// Empty and malformed worksheets are rejected rather than silently solved.
	empty1, empty1_ok := part1("")
	empty2, empty2_ok := part2("")
	assert(!empty1_ok && empty1 == 0)
	assert(!empty2_ok && empty2 == 0)
	bad1, bad1_ok := part1("1 2\n3\n+\n")
	bad2, bad2_ok := part2("1\nX\n+\n")
	assert(!bad1_ok && bad1 == 0)
	assert(!bad2_ok && bad2 == 0)

	fmt.println("day06: all sample and edge tests passed")
}
