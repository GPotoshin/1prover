package aoc_2025_day02

import "core:fmt"

// A tiny deterministic generator, so the differential tests are reproducible.
next_random :: proc(state: ^u64) -> u64 {
	state^ = state^ * 6_364_136_223_846_793_005 + 1_442_695_040_888_963_407
	return state^ >> 11
}

check :: proc(name: string, got, want: i64) {
	if got != want {
		fmt.eprintfln("%s: got %d, want %d", name, got, want)
		panic("Day 2 test failed")
	}
}

check_bool :: proc(name: string, got, want: bool) {
	if got != want {
		fmt.eprintfln("%s: got %v, want %v", name, got, want)
		panic("Day 2 test failed")
	}
}

main :: proc() {
	sample_input := "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,\n1698522-1698528,446443-446449,38593856-38593862,565653-565659,\n824824821-824824827,2121212118-2121212124"
	ranges, ok := parse_ranges(sample_input)
	assert(ok)

	// Official sample answers, computed by generating candidates.
	part1, part1_ok := sum_invalid_ids(ranges, false)
	part2, part2_ok := sum_invalid_ids(ranges, true)
	assert(part1_ok && part2_ok)
	check("sample part 1", part1, 1_227_775_554)
	check("sample part 2", part2, 4_174_379_265)
	fmt.println("day02 official sample (part 1, part 2):", part1, part2)

	// The generator must agree with the literal reading of the puzzle on every
	// range small enough to scan; the sample is such a case.
	scan1, scan1_ok := sum_invalid_ids_scan(ranges, false)
	scan2, scan2_ok := sum_invalid_ids_scan(ranges, true)
	assert(scan1_ok && scan2_ok)
	check("sample part 1 matches scan", part1, scan1)
	check("sample part 2 matches scan", part2, scan2)

	// Part 1 requires exactly two identical halves, with no leading zeroes.
	check_bool("11", invalid_id_part1(11), true)
	check_bool("1010", invalid_id_part1(1010), true)
	check_bool("123123", invalid_id_part1(123123), true)
	check_bool("101", invalid_id_part1(101), false)
	check_bool("1001", invalid_id_part1(1001), false)
	check_bool("123123123", invalid_id_part1(123123123), false)
	check_bool("0", invalid_id_part1(0), false)
	check_bool("-11", invalid_id_part1(-11), false)

	// Part 2 accepts any proper repeating chunk, including three or more copies.
	check_bool("111", invalid_id_part2(111), true)
	check_bool("1111111", invalid_id_part2(1111111), true)
	check_bool("123123123", invalid_id_part2(123123123), true)
	check_bool("121212", invalid_id_part2(121212), true)
	check_bool("1010", invalid_id_part2(1010), true)
	check_bool("101", invalid_id_part2(101), false)
	check_bool("1001", invalid_id_part2(1001), false)
	check_bool("0", invalid_id_part2(0), false)
	check_bool("-11", invalid_id_part2(-11), false)

	// The proved core makes part 1 a subset of part 2. Check it on a dense
	// sample of small IDs as well; this is the property the two part rules share.
	for n in 0..<20_000 {
		if invalid_id_part1(n) do assert(invalid_id_part2(n))
	}

	// Hand-derived aggregate constants, independent of both implementations.
	//   part 1, 1..9999: {11..99} plus {1010,1111,...,9999}
	//                    = 101 * 4905 + 495
	//   part 2, 1..99:   {11,...,99}                = 11 * 45
	//   part 2, 1..999:  plus {111,...,999}         = 111 * 45
	//   part 2, 1..9999: plus {1111..9999 by k=1 or 2, deduplicated}
	one := []Id_Range{{first = 1, last = 99}}
	two := []Id_Range{{first = 1, last = 999}}
	three := []Id_Range{{first = 1, last = 9999}}
	check("part 2 sum 1..99", sum_invalid_ids(one, true) or_else 0, 495)
	check("part 2 sum 1..999", sum_invalid_ids(two, true) or_else 0, 5_490)
	check("part 2 sum 1..9999", sum_invalid_ids(three, true) or_else 0, 500_895)
	check("part 1 sum 1..999", sum_invalid_ids(two, false) or_else 0, 495)
	check("part 1 sum 1..9999", sum_invalid_ids(three, false) or_else 0, 495_900)

	// 1111 has chunk lengths 1 and 2; it must be summed once, not twice.
	once := []Id_Range{{first = 1111, last = 1111}}
	check("deduplicated 1111", sum_invalid_ids(once, true) or_else 0, 1111)

	// Differential test: random small ranges, both parts, generator against the
	// literal scan. This is the part fafnir cannot prove, so it is tested hard.
	state: u64 = 12_345
	for _ in 0..<400 {
		a := int(next_random(&state) % 40_000) + 1
		b := a + int(next_random(&state) % 300)
		trial := []Id_Range{{first = a, last = b}}
		got1, got1_ok := sum_invalid_ids(trial, false)
		got2, got2_ok := sum_invalid_ids(trial, true)
		want1, want1_ok := sum_invalid_ids_scan(trial, false)
		want2, want2_ok := sum_invalid_ids_scan(trial, true)
		assert(got1_ok && got2_ok && want1_ok && want2_ok)
		check("random part 1", got1, want1)
		check("random part 2", got2, want2)
	}

	// A range too wide to scan is the point of the generator. Splitting it must
	// not change the total.
	wide := []Id_Range{{first = 1, last = 1_000_000_000}}
	left := []Id_Range{{first = 1, last = 123_456_789}}
	right := []Id_Range{{first = 123_456_790, last = 1_000_000_000}}
	for part_two in ([]bool{false, true}) {
		whole, whole_ok := sum_invalid_ids(wide, part_two)
		lo, lo_ok := sum_invalid_ids(left, part_two)
		hi, hi_ok := sum_invalid_ids(right, part_two)
		assert(whole_ok && lo_ok && hi_ok)
		check("wide range splits", whole, lo + hi)
		assert(whole > 0)
	}

	// Ranges with a leading zero-length side, empty input, and the length cap.
	zero := []Id_Range{{first = 0, last = 0}}
	check("zero range", sum_invalid_ids(zero, true) or_else 0, 0)
	check("empty ranges", sum_invalid_ids([]Id_Range{}, true) or_else 0, 0)
	too_long := []Id_Range{{first = 1, last = 1_000_000_000_000_000_000}}
	_, too_long_ok := sum_invalid_ids(too_long, true)
	check_bool("19-digit cap", too_long_ok, false)

	parsed_empty, empty_ok := parse_ranges("  \n")
	assert(empty_ok && len(parsed_empty) == 0)
	_, bad_ok := parse_ranges("11-22,not-a-range")
	assert(!bad_ok)
	_, reversed_ok := parse_ranges("22-11")
	assert(!reversed_ok)

	fmt.println("day02 edge, parser, and differential tests: ok")
}
