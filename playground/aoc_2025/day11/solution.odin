package aoc_2025_day11

import "core:strings"

// AoC 2025 Day 11, Reactor.  The input is a directed acyclic graph.  The
// parser keeps device names as views into the input string and uses integer
// device numbers in the graph itself.
//
// Sources:
//   https://adventofcode.com/2025/day/11 (official part 1)
//   https://baerentsen.space/aoc-2025-day-11/ (public part 2 reference)
//   https://todd.ginsberg.com/post/advent-of-code/2025/day11/

// Fixed parser capacities are explicit implementation limits; exceeding one
// returns `ok = false` rather than writing out of bounds.
MAX_DEVICES :: 128
MAX_OUTPUTS :: 16

Device :: struct {
	name: string,
	outputs: [MAX_OUTPUTS]int,
	output_count: int,
}

Graph :: struct {
	devices: [MAX_DEVICES]Device,
	device_count: int,
}

RawDevice :: struct {
	name: string,
	outputs: [MAX_OUTPUTS]string,
	output_count: int,
}

find_device :: proc(g: ^Graph, name: string) -> int {
	for i in 0..<g.device_count {
		if g.devices[i].name == name do return i
	}
	return -1
}

// Depth-first cycle check.  AoC's reactor input is acyclic; rejecting a cycle
// prevents the path counter from silently assigning a finite answer to an
// input with infinitely many walks.
visit_acyclic :: proc(g: ^Graph, node: int, state: []u8) -> bool {
	state[node] = 1
	for j in 0..<g.devices[node].output_count {
		next := g.devices[node].outputs[j]
		if state[next] == 1 do return false
		if state[next] == 0 && !visit_acyclic(g, next, state) do return false
	}
	state[node] = 2
	return true
}

graph_is_acyclic :: proc(g: ^Graph) -> bool {
	state := [MAX_DEVICES]u8{}
	for i in 0..<g.device_count {
		if state[i] == 0 && !visit_acyclic(g, i, state[:]) do return false
	}
	return true
}

// Parse the official `name: output output ...` format.  Two passes are used so
// that forward references between device names work.  The returned names borrow
// the input string; the input must therefore outlive the graph.
parse_graph :: proc(input: string) -> (g: Graph, ok: bool) {
	g = {}
	raw: [MAX_DEVICES]RawDevice
	raw_count := 0

	lines := strings.split(input, "\n")
	defer delete(lines)
	for line in lines {
		text := strings.trim(line, " \t\r")
		if len(text) == 0 do continue
		colon := strings.index(text, ":")
		if colon <= 0 do return g, false
		name := strings.trim(text[:colon], " \t")
		fields := strings.fields(text[colon + 1:])
		defer delete(fields)
		if len(fields) > MAX_OUTPUTS || raw_count >= MAX_DEVICES do return g, false
		raw[raw_count].name = name
		raw[raw_count].output_count = len(fields)
		for j in 0..<len(fields) do raw[raw_count].outputs[j] = fields[j]
		raw_count += 1
	}

	for i in 0..<raw_count {
		for j in 0..<i {
			if raw[j].name == raw[i].name do return g, false
		}
		g.devices[i].name = raw[i].name
	}
	g.device_count = raw_count

	// A device such as `out` need not have its own input line.  Add every
	// output-only name before resolving any edges.
	for i in 0..<raw_count {
		for j in 0..<raw[i].output_count {
			if find_device(&g, raw[i].outputs[j]) < 0 {
				if g.device_count >= MAX_DEVICES do return g, false
				g.devices[g.device_count].name = raw[i].outputs[j]
				g.device_count += 1
			}
		}
	}

	for i in 0..<raw_count {
		g.devices[i].output_count = 0
		for j in 0..<raw[i].output_count {
			to := find_device(&g, raw[i].outputs[j])
			if to < 0 do return g, false
			g.devices[i].outputs[g.devices[i].output_count] = to
			g.devices[i].output_count += 1
		}
	}
	if !graph_is_acyclic(&g) do return g, false
	return g, true
}

// Count paths from node to target in an already validated DAG.  Memoization is
// per target; visiting distinguishes a back edge from an already finished
// subproblem.  The public AoC input is a DAG, so the back-edge case is only a
// defensive guard for callers that construct a Graph directly.
count_paths_inner :: proc(
	g: ^Graph,
	node, target: int,
	memo: []i64,
	seen, visiting: []bool,
) -> i64 {
	if node == target do return 1
	if node < 0 || node >= g.device_count do return 0
	if seen[node] do return memo[node]
	if visiting[node] do return 0
	visiting[node] = true
	total: i64
	for j in 0..<g.devices[node].output_count {
		next := g.devices[node].outputs[j]
		total += count_paths_inner(g, next, target, memo, seen, visiting)
	}
	visiting[node] = false
	seen[node] = true
	memo[node] = total
	return total
}

count_paths :: proc(g: ^Graph, start, target: int) -> i64 {
	memo := [MAX_DEVICES]i64{}
	seen := [MAX_DEVICES]bool{}
	visiting := [MAX_DEVICES]bool{}
	return count_paths_inner(g, start, target, memo[:], seen[:], visiting[:])
}

// These two small arithmetic procedures are deliberately specified separately
// from the graph traversal.  The bound makes the machine-i64 result agree with
// exact Zahl arithmetic instead of relying on overflow behavior.
/* @Verif
requires 0 <= a && 0 <= b && 0 <= c
requires Zahl(a) * Zahl(b) * Zahl(c) <= 9_223_372_036_854_775_807
ensures result >= 0
ensures Zahl(result) == Zahl(a) * Zahl(b) * Zahl(c)
*/
route_product :: proc(a, b, c: i64) -> (result: i64) {
	result = a * b * c
	return
}

/* @Verif
requires 0 <= a && 0 <= b
requires Zahl(a) + Zahl(b) <= 9_223_372_036_854_775_807
ensures result >= 0
ensures Zahl(result) == Zahl(a) + Zahl(b)
*/
add_route_counts :: proc(a, b: i64) -> (result: i64) {
	result = a + b
	return
}

solve_part1 :: proc(g: ^Graph) -> i64 {
	you := find_device(g, "you")
	out := find_device(g, "out")
	if you < 0 || out < 0 do return 0
	return count_paths(g, you, out)
}

// Part 2 asks for svr-to-out paths visiting both dac and fft.  In a DAG the
// two possible waypoint orders are disjoint, so multiply the three segment
// counts for each order and add the two route totals.
solve_part2 :: proc(g: ^Graph) -> i64 {
	svr := find_device(g, "svr")
	dac := find_device(g, "dac")
	fft := find_device(g, "fft")
	out := find_device(g, "out")
	if svr < 0 || dac < 0 || fft < 0 || out < 0 do return 0

	route_df := route_product(
		count_paths(g, svr, dac),
		count_paths(g, dac, fft),
		count_paths(g, fft, out),
	)
	route_fd := route_product(
		count_paths(g, svr, fft),
		count_paths(g, fft, dac),
		count_paths(g, dac, out),
	)
	return add_route_counts(route_df, route_fd)
}
