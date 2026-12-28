package aoc_2025_day03

import "core:strings"

// AoC 2025 Day 3, Lobby.
// Official statement: https://adventofcode.com/2025/day/3
// Public part-2 reference (including the twelve-digit sample):
// https://notes.club/tylerj/aoc/lib/advent_of_code/2025/day-03
//
// A bank is a slice of decimal digits in 1..9. The part-1 contract is the
// ordered-pair maximum from the original reference. Part 2 chooses exactly
// twelve batteries without rearranging them; its greedy optimality argument is
// executable-tested here rather than claimed as a fafnir proof.

/* @Verif
pair_value :: pred(a: []int, i, j: int) -> Zahl { 10 * Zahl(a[i]) + Zahl(a[j]) }
valid_pair :: pred(a: []int, i, j: int) -> bool { 0 <= i && i < j && j < len(a) }
processed_pair :: pred(i, j, x, y: int) -> bool { x < i || (x == i && y < j) }
is_best_pair :: pred(best: int, a: []int) -> bool {
	(exists i in 0..<len(a), j in i + 1..<len(a) :: Zahl(best) == pair_value(a, i, j))
	&& (forall i in 0..<len(a), j in i + 1..<len(a) :: pair_value(a, i, j) <= Zahl(best))
}
*/

/* @Verif
requires 2 <= len(a) && len(a) <= 100
requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 9
ensures is_best_pair(result, a)
ensures 11 <= result && result <= 99
*/
max_joltage_part1 :: proc(a: []int) -> (result: int) {
	result = 0
	has_best := false
	best_i, best_j := 0, 1
	/* @Verif
	invariant 0 <= i && i <= len(a) - 1
	invariant 0 <= result && result <= 99
	invariant has_best == (i > 0)
	invariant has_best ==> 11 <= result
	invariant forall x in 0..<len(a), y in x + 1..<len(a) :: x < i ==> pair_value(a, x, y) <= Zahl(result)
	invariant has_best ==> (valid_pair(a, best_i, best_j) && best_i < i && pair_value(a, best_i, best_j) == Zahl(result))
	decreases len(a) - 1 - i
	*/
	for i in 0..<len(a) - 1 {
		/* @Verif
		invariant 0 <= j && j <= len(a)
		invariant 0 <= result && result <= 99
		invariant has_best == (i > 0 || j > i + 1)
		invariant has_best ==> 11 <= result
		invariant forall x in 0..<len(a), y in x + 1..<len(a) :: processed_pair(i, j, x, y) ==> pair_value(a, x, y) <= Zahl(result)
		invariant has_best ==> (valid_pair(a, best_i, best_j) && processed_pair(i, j, best_i, best_j) && pair_value(a, best_i, best_j) == Zahl(result))
		decreases len(a) - j
		*/
		for j in i + 1..<len(a) {
			value := 10 * a[i] + a[j]
			if !has_best || value > result {
				result = value
				best_i = i
				best_j = j
				has_best = true
			}
		}
	}
	return
}

// Part 2: at each of the twelve positions, take the largest digit that still
// leaves enough digits to fill the remaining positions. The search interval's
// right endpoint is inclusive; `last` below is therefore len(a) - remaining.
// Invalid short banks return zero; official inputs always contain at least 12
// digits. No optimality @Verif claim is made for this procedure.
max_joltage_part2 :: proc(a: []int) -> (result: int) {
	if len(a) < 12 do return 0
	start := 0
	for offset in 0..<12 {
		remaining := 12 - offset
		last := len(a) - remaining
		best := start
		for i in start..<last + 1 {
			if a[i] > a[best] do best = i
		}
		result = result * 10 + a[best]
		start = best + 1
	}
	return
}

// Aggregate adapters are intentionally executable-only: fafnir does not
// currently support a []int nested in another slice type in these clauses.
total_part1 :: proc(banks: [][]int) -> (result: int) {
	for bank in banks do result += max_joltage_part1(bank)
	return
}

total_part2 :: proc(banks: [][]int) -> (result: int) {
	for bank in banks do result += max_joltage_part2(bank)
	return
}

// Parse one official bank into caller-provided storage. The returned slice
// borrows that storage and is valid only while the storage remains alive.
parse_bank :: proc(text: string, storage: []int) -> (digits: []int, ok: bool) {
	if len(text) == 0 || len(storage) < len(text) do return nil, false
	for i in 0..<len(text) {
		ch := text[i]
		if ch < '1' || ch > '9' do return nil, false
		storage[i] = int(ch - '0')
	}
	return storage[:len(text)], true
}

// Parse whitespace-separated banks. The caller releases the result with
// free_banks. This adapter, like the aggregate adapters, is executable-only.
parse_banks :: proc(input: string) -> (banks: [][]int, ok: bool) {
	parts := strings.fields(input)
	defer delete(parts)
	banks = make([][]int, len(parts))
	for part, i in parts {
		storage := make([]int, len(part))
		digits, good := parse_bank(part, storage)
		if !good {
			for j in 0..<i do delete(banks[j])
			delete(banks)
			return nil, false
		}
		banks[i] = digits
	}
	return banks, true
}

free_banks :: proc(banks: [][]int) {
	for bank in banks do delete(bank)
	delete(banks)
}
