package aoc_2025_day06

import "core:strings"
import "core:strconv"

// AoC 2025 Day 6, Trash Compactor. The worksheet is ASCII; spaces are
// significant for Part 2. Verified arithmetic cores use bounded int arithmetic
// and exact Zahl predicates. Text parsing and worksheet traversal are executable-only.
Operation :: enum {
	Add,
	Multiply,
}

/* @Verif
sum_prefix :: pred(a: []int, n: int) -> Zahl {
	decreases n
	0 if n <= 0 else sum_prefix(a, n - 1) + Zahl(a[n - 1])
}
product_prefix :: pred(a: []int, n: int) -> Zahl {
	decreases n
	1 if n <= 0 else product_prefix(a, n - 1) * Zahl(a[n - 1])
}
*/

/* @Verif
requires len(a) <= 1000
requires forall k in 0..<len(a) :: 0 <= a[k] && a[k] <= 1000
ensures result >= 0
ensures result <= 1000 * len(a)
ensures Zahl(result) == sum_prefix(a, len(a))
*/
sum_numbers :: proc(a: []int) -> (result: int) {
	result = 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant result >= 0
	invariant result <= 1000 * i
	invariant Zahl(result) == sum_prefix(a, i)
	decreases len(a) - i
	*/
	for i in 0..<len(a) {
		result += a[i]
	}
	return
}

/* @Verif
requires len(a) <= 6
requires forall k in 0..<len(a) :: 0 <= a[k] && a[k] <= 1000
ensures result >= 0
ensures result <= 1_000_000_000_000_000_000
ensures Zahl(result) == product_prefix(a, len(a))
*/
product_numbers :: proc(a: []int) -> (result: int) {
	result = 1
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant result >= 0
	invariant result <= 1_000_000_000_000_000_000
	invariant Zahl(result) == product_prefix(a, i)
	decreases len(a) - i
	*/
	for i in 0..<len(a) {
		result *= a[i]
	}
	return
}

/* @Verif
requires len(a) <= 6
requires forall k in 0..<len(a) :: 0 <= a[k] && a[k] <= 1000
ensures result >= 0
ensures multiply ==> Zahl(result) == product_prefix(a, len(a))
ensures !multiply ==> Zahl(result) == sum_prefix(a, len(a))
*/
eval_numbers :: proc(a: []int, multiply: bool) -> (result: int) {
	if multiply do return product_numbers(a)
	return sum_numbers(a)
}

// Return a character as a space past the end of a row. This lets the Part 2
// solver treat all rows as if they were padded to the worksheet width.
row_char :: proc(row: string, col: int) -> u8 {
	if col < 0 || col >= len(row) do return ' '
	return row[col]
}

blank_column :: proc(rows: []string, col: int) -> bool {
	for row in rows {
		if row_char(row, col) != ' ' do return false
	}
	return true
}

find_operation :: proc(rows: []string, lo, hi: int) -> (op: Operation, ok: bool) {
	if len(rows) < 2 do return
	found := false
	for c in lo..=hi {
		ch := row_char(rows[len(rows) - 1], c)
		if ch == ' ' do continue
		candidate: Operation
		if ch == '+' {
			candidate = .Add
		} else if ch == '*' {
			candidate = .Multiply
		} else {
			return
		}
		if found do return
		op = candidate
		found = true
	}
	ok = found
	return
}

// Evaluate one raw character-block. Columns are visited right-to-left and
// digits within each column are read top-to-bottom, as required for Part 2.
eval_block :: proc(rows: []string, lo, hi: int) -> (result: i128, ok: bool) {
	if len(rows) < 2 || lo < 0 || hi < lo do return
	op, op_ok := find_operation(rows, lo, hi)
	if !op_ok do return
	numbers := make([dynamic]int, 0)
	for offset in 0..<hi - lo + 1 {
		c := hi - offset
		value := 0
		has_digit := false
		for r in 0..<len(rows) - 1 {
			ch := row_char(rows[r], c)
			if ch == ' ' do continue
			if ch < '0' || ch > '9' do return
			d := int(ch) - int('0')
			if value > (max(int) - d) / 10 do return
			value = value * 10 + d
			has_digit = true
		}
		if has_digit do append(&numbers, value)
	}
	if len(numbers) == 0 do return
	result = i128(eval_numbers(numbers[:], op == .Multiply))
	ok = true
	return
}

// Part 2 over already split raw rows. A full blank column separates problems.
part2_from_rows :: proc(rows: []string) -> (result: i128, ok: bool) {
	if len(rows) < 2 do return
	width := 0
	for row in rows do if len(row) > width do width = len(row)
	if width == 0 do return
	block_start := -1
	for c in 0..=width {
		at_separator := c == width || blank_column(rows, c)
		if at_separator {
			if block_start >= 0 {
				value, block_ok := eval_block(rows, block_start, c - 1)
				if !block_ok do return
				result += value
				block_start = -1
			}
		} else if block_start < 0 {
			block_start = c
		}
	}
	ok = true
	return
}

// Split text into nonempty raw rows without trimming spaces. Empty lines are
// not meaningful worksheet rows; all other whitespace is preserved.
raw_rows :: proc(text: string) -> (rows: [dynamic]string, ok: bool) {
	lines, err := strings.split_lines(text)
	if err != nil do return
	for line in lines {
		if line == "" do continue
		append(&rows, line)
	}
	ok = len(rows) > 0
	return
}

// Part 1: whitespace-separated numbers form columns; the last row contains
// one operation per column. This parser intentionally does not claim a proof.
part1_from_rows :: proc(rows: []string) -> (result: i128, ok: bool) {
	if len(rows) < 2 do return
	fields_rows := make([dynamic][]string, 0)
	for r in 0..<len(rows) - 1 {
		fields := strings.fields(rows[r])
		if len(fields) == 0 do return
		append(&fields_rows, fields)
	}
	operations := strings.fields(rows[len(rows) - 1])
	if len(operations) == 0 do return
	for fields in fields_rows do if len(fields) != len(operations) do return
	for c in 0..<len(operations) {
		op := operations[c]
		if op != "+" && op != "*" do return
		numbers := make([dynamic]int, 0)
		for r in 0..<len(fields_rows) {
			n, parse_ok := strconv.parse_int(fields_rows[r][c])
			if !parse_ok || n < 0 do return
			append(&numbers, n)
		}
		result += i128(eval_numbers(numbers[:], op == "*"))
	}
	ok = true
	return
}

part1 :: proc(text: string) -> (result: i128, ok: bool) {
	rows, rows_ok := raw_rows(text)
	if !rows_ok do return
	return part1_from_rows(rows[:])
}

part2 :: proc(text: string) -> (result: i128, ok: bool) {
	rows, rows_ok := raw_rows(text)
	if !rows_ok do return
	return part2_from_rows(rows[:])
}
