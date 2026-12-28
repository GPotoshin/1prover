package aoc_2025_day10

// AoC 2025 Day 10, Factory.
// Official statement: https://adventofcode.com/2025/day/10
// Public references for the two different button semantics:
// https://notes.hamatti.org/technology/advent-of-code/2025/day-10
// https://raw.githubusercontent.com/fizbin/adventofcode/main/aoc2025/aoc10b.py
//
// Part 1 toggles lights, so only button parity matters; subset enumeration
// (with a BFS fallback for large machines) finds the shortest sequence.
// Part 2 increments joltage counters instead.  The latter is a nonnegative
// integer linear minimization problem.  The search below decomposes press
// counts into binary digits and uses Dijkstra's algorithm on the remaining
// joltage vector.  Only subset_xor and subset_count have proved contracts;
// the subset minimizer, machine adapter, and part 2 search are executable-only,
// with no optimization proof claimed.

// Executable part 2 search resource limits, not additional puzzle rules.
MAX_COUNTERS :: 16
MAX_BUTTONS :: 20

Button :: struct {
	mask: u64,       // part 1: bit i is light i
	lights: []int,  // part 2: counter indices incremented by this button
}

Machine :: struct {
	target: u64,
	light_count: int,
	buttons: []Button,
	joltage: []int,
}

/* @Verif
selected_mask :: pred(masks: []u64, subset, i: int) -> u64 {
	masks[i] if subset & (1 << uint(i)) != 0 else 0
}
subset_xor_exact :: pred(masks: []u64, subset, n: int) -> u64 {
	decreases n
	0 if n <= 0 else subset_xor_exact(masks, subset, n - 1) ~ selected_mask(masks, subset, n - 1)
}
subset_count_exact :: pred(subset, n: int) -> int {
	decreases n
	0 if n <= 0 else subset_count_exact(subset, n - 1) + (1 if subset & (1 << uint(n - 1)) != 0 else 0)
}
*/

// XOR of the buttons selected by subset, considering the first n masks.
/* @Verif
requires 0 <= n && n <= len(masks) && len(masks) <= 20
ensures result == subset_xor_exact(masks, subset, n)
*/
subset_xor :: proc(masks: []u64, subset, n: int) -> (result: u64) {
	result = 0
	/* @Verif
	invariant 0 <= i && i <= n
	invariant result == subset_xor_exact(masks, subset, i)
	decreases n - i
	*/
	for i in 0..<n {
		if subset & (1 << uint(i)) != 0 do result ~= masks[i]
	}
	return
}

// Number of selected buttons among the first n bit positions.
/* @Verif
requires 0 <= n && n <= 20
ensures result == subset_count_exact(subset, n)
*/
subset_count :: proc(subset, n: int) -> (result: int) {
	result = 0
	/* @Verif
	invariant 0 <= i && i <= n
	invariant result == subset_count_exact(subset, i)
	decreases n - i
	*/
	for i in 0..<n {
		if subset & (1 << uint(i)) != 0 do result += 1
	}
	return
}

// BFS fallback for machines too large for safe subset-shift enumeration.
min_light_presses_bfs :: proc(target: u64, masks: []u64) -> int {
	if target == 0 do return 0
	distances := make(map[u64]int)
	defer delete(distances)
	queue := make([dynamic]u64, 0)
	defer delete(queue)
	distances[0] = 0
	append(&queue, 0)
	head := 0
	for head < len(queue) {
		state := queue[head]
		head += 1
		distance := distances[state]
		for mask in masks {
			next := state ~ mask
			if _, seen := distances[next]; seen do continue
			distances[next] = distance + 1
			if next == target do return distance + 1
			append(&queue, next)
		}
	}
	return -1
}

// Part 1 mathematical core: shortest number of toggles from all-off to
// target.  Pressing a button twice cancels it, so subset enumeration is exact.
// Returning -1 means that the target is unreachable.
min_light_presses_masks :: proc(target: u64, masks: []u64) -> int {
	if target == 0 do return 0
	if len(masks) > MAX_BUTTONS do return min_light_presses_bfs(target, masks)
	best := len(masks) + 1
	for subset in 0..<(1 << uint(len(masks))) {
		if subset_xor(masks, subset, len(masks)) == target {
			count := subset_count(subset, len(masks))
			if count < best do best = count
		}
	}
	return best if best <= len(masks) else -1
}

// Adapt the machine's structured buttons to the proved mask core.
min_light_presses :: proc(machine: Machine) -> int {
	masks := make([]u64, len(machine.buttons))
	defer delete(masks)
	for button, i in machine.buttons do masks[i] = button.mask
	return min_light_presses_masks(machine.target, masks)
}

part1 :: proc(machines: []Machine) -> int {
	total := 0
	for machine in machines {
		presses := min_light_presses(machine)
		if presses < 0 do return -1
		total += presses
	}
	return total
}

// A pressing is one use of each button in a subset.  Its increments are
// counted per joltage counter; the fixed array keeps search states comparable
// and usable as Odin map keys.
Pressing :: struct {
	count: int,
	increments: [MAX_COUNTERS]int,
}

Search_State :: struct {
	factor: int,
	remaining: [MAX_COUNTERS]int,
}

Queue_Entry :: struct {
	distance: int,
	state: Search_State,
}

build_pressings :: proc(buttons: []Button, counters: int, out: ^[dynamic]Pressing) -> bool {
	if counters < 0 || counters > MAX_COUNTERS || len(buttons) > MAX_BUTTONS do return false
	for subset in 0..<(1 << uint(len(buttons))) {
		pressing: Pressing
		for b in 0..<len(buttons) {
			if (subset & (1 << uint(b))) == 0 do continue
			pressing.count += 1
			for light in buttons[b].lights {
				if light < 0 || light >= counters do return false
				pressing.increments[light] += 1
			}
		}
		append(out, pressing)
	}
	return true
}

state_is_zero :: proc(state: Search_State, counters: int) -> bool {
	for i in 0..<counters do if state.remaining[i] != 0 do return false
	return true
}

heap_push :: proc(heap: ^[dynamic]Queue_Entry, item: Queue_Entry) {
	append(heap, item)
	i := len(heap) - 1
	for i > 0 {
		parent := (i - 1) / 2
		if heap[parent].distance <= item.distance do break
		heap[i] = heap[parent]
		i = parent
	}
	heap[i] = item
}

heap_pop :: proc(heap: ^[dynamic]Queue_Entry) -> (result: Queue_Entry) {
	result = heap[0]
	last := pop(heap)
	if len(heap) == 0 do return
	item := last
	i := 0
	for 2 * i + 1 < len(heap) {
		child := 2 * i + 1
		if child + 1 < len(heap) && heap[child + 1].distance < heap[child].distance do child += 1
		if heap[child].distance >= item.distance do break
		heap[i] = heap[child]
		i = child
	}
	heap[i] = item
	return
}

// Exact part 2 search for one machine.  At factor r, a subset pressing with
// counter vector p is allowed when it has the same parity as remaining/r;
// subtracting r*p makes every counter divisible by 2*r.  Its cost is r times
// the number of buttons in the subset.  Binary decomposition of any
// nonnegative integer solution gives such a path, so Dijkstra minimizes the
// total number of presses.  -1 means invalid input or no solution.
min_joltage_presses :: proc(machine: Machine) -> int {
	counters := len(machine.joltage)
	if counters > MAX_COUNTERS || len(machine.buttons) > MAX_BUTTONS do return -1
	for target in machine.joltage do if target < 0 do return -1
	if counters == 0 do return 0

	pressings := make([dynamic]Pressing, 0)
	defer delete(pressings)
	if !build_pressings(machine.buttons, counters, &pressings) do return -1

	start: Search_State
	start.factor = 1
	for target, i in machine.joltage do start.remaining[i] = target
	if state_is_zero(start, counters) do return 0

	distances := make(map[Search_State]int)
	defer delete(distances)
	settled := make(map[Search_State]bool)
	defer delete(settled)
	heap := make([dynamic]Queue_Entry, 0)
	defer delete(heap)
	distances[start] = 0
	heap_push(&heap, Queue_Entry{0, start})

	for len(heap) > 0 {
		entry := heap_pop(&heap)
		if done, seen := settled[entry.state]; seen && done do continue
		settled[entry.state] = true
		if state_is_zero(entry.state, counters) do return entry.distance
		if entry.state.factor > max(int) / 2 do continue

		for pressing in pressings[:] {
			next := entry.state
			next.factor = entry.state.factor * 2
			valid := true
			for i in 0..<counters {
				remaining := entry.state.remaining[i]
				if remaining % entry.state.factor != 0 {
					valid = false
					break
				}
				if (remaining / entry.state.factor) % 2 != pressing.increments[i] % 2 {
					valid = false
					break
				}
				if pressing.increments[i] != 0 && entry.state.factor > max(int) / pressing.increments[i] {
					valid = false
					break
				}
				value := remaining - entry.state.factor * pressing.increments[i]
				if value < 0 {
					valid = false
					break
				}
				next.remaining[i] = value
			}
			if !valid do continue
			if pressing.count != 0 && entry.state.factor > (max(int) - entry.distance) / pressing.count do continue
			new_distance := entry.distance + entry.state.factor * pressing.count
			if old, seen := distances[next]; seen && old <= new_distance do continue
			distances[next] = new_distance
			heap_push(&heap, Queue_Entry{new_distance, next})
		}
	}
	return -1
}

part2 :: proc(machines: []Machine) -> int {
	total := 0
	for machine in machines {
		presses := min_joltage_presses(machine)
		if presses < 0 do return -1
		total += presses
	}
	return total
}
