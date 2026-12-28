package aoc_attempt_coverage_matrix

// One construct per procedure, to see which parts of idiomatic Odin odin-prover
// can talk about. The verdicts are quoted in ../../../ODIN_PROVER_EVALUATION.md
// §2.1.
//
//   ./odin-prover playground/aoc_2025/attempts/coverage_matrix -no-cache -all -jobs:1

import "core:strings"

Item :: struct {
	value: int,
	tags:  [4]int,
}

Box :: struct {
	items: [4]Item,
	other: int,
}

// 1. struct field mutation through a pointer: proved
// @Verif requires p != nil
// @Verif ensures result == p.value
bump :: proc(p: ^Item) -> (result: int) {
	p.value += 1
	return p.value
}

// 2. local struct mutation: proved (the sum overflows past 2^62, and the
// report says so precisely: "'it.value + it.tags[0]' on line 36 overflows here")
// @Verif requires 0 <= n && n <= 1_000_000
// @Verif ensures result >= 0
local_struct :: proc(n: int) -> (result: int) {
	it := Item{}
	it.value = n
	it.tags[0] = n
	result = it.value + it.tags[0]
	return
}

// 3. scalar field of a struct that also holds an array of structs: proved
// @Verif ensures result == box.other
read_scalar_beside_array :: proc(box: Box) -> (result: int) {
	return box.other
}

// 4. reading through the array-of-structs field: refused
// @Verif ensures result == box.items[0].value
read_through_array :: proc(box: Box) -> (result: int) {
	return box.items[0].value
}

// 5. slice of slices: refused
// @Verif requires len(a) <= 4
// @Verif ensures result >= 0
slice_of_slices :: proc(a: [][]int) -> (result: int) {
	for row in a do result += len(row)
	return
}

// 6. dynamic array: refused (only make([]T, n) is supported)
// @Verif requires len(a) <= 100
// @Verif ensures result == len(a)
dynamic_array :: proc(a: []int) -> (result: int) {
	buf := make([dynamic]int, 0, len(a))
	defer delete(buf)
	for x in a do append(&buf, x)
	return len(buf)
}

// 7. map with int keys: proved
// @Verif requires len(a) <= 100
// @Verif ensures result >= 0
map_scalar :: proc(a: []int) -> (result: int) {
	seen := make(map[int]bool)
	defer delete(seen)
	for x in a {
		if x in seen do continue
		seen[x] = true
		result += 1
	}
	return
}

// 8. map keyed by a struct: refused
// @Verif requires 0 <= n && n <= 10
// @Verif ensures result >= 0
map_struct_key :: proc(n: int) -> (result: int) {
	seen := make(map[Item]bool)
	defer delete(seen)
	for i in 0..<n do seen[Item{value = i}] = true
	result = len(seen)
	return
}

// 9. i128 product divided down: not proved (5.3 s, hint blames min(i128) / -1)
// @Verif requires -1_000_000 <= a && a <= 1_000_000
// @Verif ensures result >= 0
big_arithmetic :: proc(a: int) -> (result: int) {
	x := i128(a) * i128(a)
	result = int(x / 1000)
	return
}

// 10. u64 bit operations in code: proved
// @Verif requires 0 <= shift && shift < 40
// @Verif ensures result >= 0
bits_in_code :: proc(value: u64, shift: int) -> (result: int) {
	masked := (value & 0xff) << uint(shift)
	masked &= masked - 1
	result = int(masked & 3)
	return
}

// 11. local enum and switch: proved
// @Verif ensures result >= 0
enum_switch :: proc(kind: int) -> (result: int) {
	op: enum {
		Add,
		Mul,
	}
	op = .Add if kind == 0 else .Mul
	switch op {
	case .Add:
		result = 1
	case .Mul:
		result = 2
	}
	return
}

// 12. string length and byte reads: proved
// @Verif requires len(s) <= 100
// @Verif ensures result >= 0
string_bytes :: proc(s: string) -> (result: int) {
	for i in 0..<len(s) {
		if s[i] == 'x' do result += 1
	}
	return
}

// 13. stdlib call without clauses: refused
// @Verif requires len(s) <= 100
// @Verif ensures result >= 0
stdlib_call :: proc(s: string) -> (result: int) {
	return len(strings.fields(s))
}

// 14. range-for and index-for over the same slice: proved
// @Verif requires len(a) <= 100
// @Verif ensures result == len(a)
two_loops :: proc(a: []int) -> (result: int) {
	for _ in a do result += 1
	for i in 0..<len(a) do result -= 1
	for i in 0..<len(a) {
		result += 1
		_ = i
	}
	return
}

// 15. address of a slice element: refused
// @Verif requires 1 <= len(a) && len(a) <= 100
// @Verif ensures result == a[0]
element_pointer :: proc(a: []int) -> (result: int) {
	p := &a[0]
	return p^
}

// 16. recursive procedure with a recursive pred: proved
// @Verif requires 0 <= n && n <= len(a) && len(a) <= 100
// @Verif ensures result == sum_prefix(a, n)
sum_rec :: proc(a: []int, n: int) -> (result: int) {
	/* @Verif
	sum_prefix :: pred(a: []int, k: int) -> int { 0 if k <= 0 else sum_prefix(a, k - 1) + a[k - 1] }
	*/
	if n == 0 do return 0
	return a[n - 1] + sum_rec(a, n - 1)
}

main :: proc() {}
