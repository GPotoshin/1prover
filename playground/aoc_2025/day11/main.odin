package aoc_2025_day11

import "core:fmt"

sample_part1 :: `aaa: you hhh
you: bbb ccc
bbb: ddd eee
ccc: ddd eee fff
ddd: ggg
eee: out
fff: out
ggg: out
hhh: ccc fff iii
iii: out`

// Public Part 2 example (the same graph quoted by the Reactor references).
sample_part2 :: `svr: aaa bbb
aaa: fft
fft: ccc
bbb: tty
tty: ccc
ccc: ddd eee
ddd: hub
hub: fff
eee: dac
dac: fff
fff: ggg hhh
ggg: out
hhh: out`

require :: proc(condition: bool, message: string) {
	if !condition do panic(message)
}

check_count :: proc(name: string, got, want: i64) {
	if got != want {
		fmt.eprintfln("%s: got %d, want %d", name, got, want)
		panic("Day 11 test failed")
	}
	fmt.printfln("PASS %s = %d", name, got)
}

main :: proc() {
	g1, ok1 := parse_graph(sample_part1)
	require(ok1, "Day 11 part 1 sample parsing failed")
	check_count("official part 1 sample", solve_part1(&g1), 5)

	g2, ok2 := parse_graph(sample_part2)
	require(ok2, "Day 11 part 2 reference sample parsing failed")
	check_count("part 2 reference sample", solve_part2(&g2), 2)

	// A direct connection is one path, and an empty output list is valid.
	direct, direct_ok := parse_graph("you: out\nout:")
	require(direct_ok, "Day 11 direct graph parsing failed")
	check_count("direct path", solve_part1(&direct), 1)

	// A route that reaches only one required waypoint does not count.
	one_waypoint, one_ok := parse_graph("svr: fft\nfft: out\nout:")
	require(one_ok, "Day 11 one-waypoint graph parsing failed")
	check_count("one waypoint is insufficient", solve_part2(&one_waypoint), 0)

	// The other waypoint order is accepted by the part 2 recurrence.
	dac_first, dac_ok := parse_graph("svr: dac\ndac: fft\nfft: out\nout:")
	require(dac_ok, "Day 11 waypoint graph parsing failed")
	check_count("dac before fft", solve_part2(&dac_first), 1)

	// Missing labels produce zero rather than an out-of-bounds access.
	missing, missing_ok := parse_graph("you: aaa\naaa: bbb")
	require(missing_ok, "Day 11 missing-label graph parsing failed")
	check_count("missing out label", solve_part1(&missing), 0)

	// Cycles are rejected by the parser instead of causing unbounded recursion.
	_, cyclic_ok := parse_graph("a: b\nb: a")
	require(!cyclic_ok, "Day 11 cycle was not rejected")
	fmt.println("PASS cyclic input rejected")

	// Exercise the specified exact-arithmetic helpers at a large, in-range value.
	check_count("route product i64", route_product(1_000_000, 1_000_000, 1_000_000), 1_000_000_000_000_000_000)
	check_count("route sum i64", add_route_counts(1_000_000_000_000_000_000, 2), 1_000_000_000_000_000_002)
}
