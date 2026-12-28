package aoc_2025_day05

import "core:strings"
import "core:strconv"

// AoC 2025 Day 5, Cafeteria. Ranges are inclusive and may overlap.
// The verified cores use int with explicit bounds; the parser is executable-only.
Range :: struct {
	lo: int,
	hi: int,
}

Database :: struct {
	ranges: [dynamic]Range,
	available: [dynamic]int,
}

/* @Verif
range_has :: pred(r: Range, x: int) -> bool { r.lo <= x && x <= r.hi }
fresh_prefix :: pred(rs: []Range, n: int, x: int) -> bool {
	decreases n
	false if n <= 0 else fresh_prefix(rs, n - 1, x) || range_has(rs[n - 1], x)
}
fresh_count_prefix :: pred(rs: []Range, ids: []int, n: int) -> Zahl {
	decreases n
	0 if n <= 0 else fresh_count_prefix(rs, ids, n - 1) + (1 if fresh_prefix(rs, len(rs), ids[n - 1]) else 0)
}
range_length :: pred(r: Range) -> Zahl { Zahl(r.hi) - Zahl(r.lo) + 1 }
*/

/* @Verif
ensures result == range_has(r, x)
*/
range_contains :: proc(r: Range, x: int) -> (result: bool) {
	return r.lo <= x && x <= r.hi
}

/* @Verif
requires 0 <= r.lo
requires r.lo <= r.hi
requires r.hi <= 1_000_000_000_000_000
ensures result >= 1
ensures Zahl(result) == range_length(r)
*/
range_size :: proc(r: Range) -> (result: int) {
	return r.hi - r.lo + 1
}

/* @Verif
ensures result == fresh_prefix(rs, len(rs), x)
*/
is_fresh :: proc(rs: []Range, x: int) -> (result: bool) {
	result = false
	/* @Verif
	invariant 0 <= i && i <= len(rs)
	invariant result == fresh_prefix(rs, i, x)
	decreases len(rs) - i
	*/
	for i in 0..<len(rs) {
		if range_contains(rs[i], x) do result = true
	}
	return
}

/* @Verif
requires len(ids) <= 1000
ensures result >= 0
ensures result <= len(ids)
ensures Zahl(result) == fresh_count_prefix(rs, ids, len(ids))
*/
count_fresh_available :: proc(rs: []Range, ids: []int) -> (result: int) {
	result = 0
	/* @Verif
	invariant 0 <= i && i <= len(ids)
	invariant 0 <= result && result <= i
	invariant Zahl(result) == fresh_count_prefix(rs, ids, i)
	decreases len(ids) - i
	*/
	for i in 0..<len(ids) {
		if is_fresh(rs, ids[i]) do result += 1
	}
	return
}

// Sort by the lower endpoint. This is intentionally executable-only: the
// aggregate union proof is kept separate from the small proved cores above.
sort_ranges :: proc(rs: []Range) {
	for i in 1..<len(rs) {
		j := i
		for j > 0 && rs[j - 1].lo > rs[j].lo {
			tmp := rs[j - 1]
			rs[j - 1] = rs[j]
			rs[j] = tmp
			j -= 1
		}
	}
}

// Part 2: count the union of all ranges, not just the available IDs.
// Overlapping ranges are coalesced; adjacent ranges may remain separate because
// their inclusive lengths still add to the same union size. The input is sorted
// in place. No contract is claimed for this aggregate yet.
count_fresh_ids :: proc(rs: []Range) -> (result: int) {
	if len(rs) == 0 do return 0
	sort_ranges(rs)
	current := rs[0]
	for i in 1..<len(rs) {
		next := rs[i]
		if next.lo <= current.hi {
			if next.hi > current.hi do current.hi = next.hi
		} else {
			result += current.hi - current.lo + 1
			current = next
		}
	}
	result += current.hi - current.lo + 1
	return
}

// Parse the two database sections. This is a real Odin parser, but it is not
// part of the @Verif boundary because it uses allocating standard-library code.
parse_database :: proc(text: string) -> (db: Database, ok: bool) {
	db.ranges = make([dynamic]Range, 0)
	db.available = make([dynamic]int, 0)
	lines, err := strings.split_lines(text)
	if err != nil do return
	in_available := false
	for raw_line in lines {
		line := strings.trim_space(raw_line)
		if line == "" {
			in_available = true
			continue
		}
		if !in_available {
			dash := strings.index_byte(line, '-')
			if dash <= 0 || dash >= len(line) - 1 do return
			lo, lo_ok := strconv.parse_int(line[:dash])
			hi, hi_ok := strconv.parse_int(line[dash + 1:])
			if !lo_ok || !hi_ok || lo > hi do return
			append(&db.ranges, Range{lo = lo, hi = hi})
		} else {
			id, id_ok := strconv.parse_int(line)
			if !id_ok do return
			append(&db.available, id)
		}
	}
	ok = true
	return
}
