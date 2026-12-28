package aoc_2025_day02

import "core:strconv"
import "core:strings"

// AoC 2025 Day 2, Gift Shop.
// IDs are handled as decimal digits in the verified core. The integer and text
// adapters below are executable-only; they do not claim a fafnir proof.
Id_Range :: struct {
	first, last: int,
}

/* @Verif
// A part-1 ID is a nonempty even-length digit sequence whose two halves are
// identical. A part-2 ID has a proper chunk length k which divides its length
// and whose chunk repeats at least twice. The chunk test compares each digit
// with the digit one chunk earlier, so no string operations are needed.
repeated_twice :: pred(a: []int) -> bool {
	len(a) > 0 && len(a) % 2 == 0 &&
	forall i in 0..<len(a) / 2 :: a[i] == a[i + len(a) / 2]
}

repeated_chunk :: pred(a: []int, k: int) -> bool {
	0 < k && k < len(a) && len(a) % k == 0 &&
	forall i in k..<len(a) :: a[i] == a[i - k]
}

invalid_repeated :: pred(a: []int) -> bool {
	len(a) > 0 && (exists k in 1..<len(a) :: repeated_chunk(a, k))
}
*/

// Part 1 digit core: compare the two halves without constructing strings.
/* @Verif
requires len(a) <= 100
ensures result == repeated_twice(a)
ensures result ==> invalid_repeated(a)
*/
invalid_twice_digits :: proc(a: []int) -> (result: bool) {
	half := len(a) / 2
	matches := true
	/* @Verif
	invariant 0 <= i && i <= half
	invariant matches == (forall k in 0..<i :: a[k] == a[k + half])
	decreases half - i
	*/
	for i in 0..<half {
		if a[i] != a[i + half] do matches = false
	}
	result = len(a) > 0 && len(a) % 2 == 0 && matches
	return
}

// Check one candidate chunk length. The postcondition is the periodicity part
// of repeated_chunk; the caller separately checks that k is a proper divisor.
/* @Verif
requires 0 < k && k <= len(a)
ensures result == (forall i in k..<len(a) :: a[i] == a[i - k])
*/
chunk_matches_digits :: proc(a: []int, k: int) -> (result: bool) {
	result = true
	/* @Verif
	invariant k <= i && i <= len(a)
	invariant result == (forall j in k..<i :: a[j] == a[j - k])
	decreases len(a) - i
	*/
	for i in k..<len(a) {
		if a[i] != a[i - k] do result = false
	}
	return
}

// Part 2 digit core: try every proper chunk length and count an ID only once,
// even when several chunk lengths describe the same repetition.
/* @Verif
requires 1 <= len(a) && len(a) <= 100
ensures result == invalid_repeated(a)
*/
invalid_repeated_digits :: proc(a: []int) -> (result: bool) {
	result = false
	/* @Verif
	invariant 1 <= k && k <= len(a)
	invariant result == (exists j in 1..<k :: repeated_chunk(a, j))
	decreases len(a) - k
	*/
	for k := 1; k < len(a); k += 1 {
		matches := chunk_matches_digits(a, k)
		if len(a) % k == 0 && matches do result = true
	}
	return
}

// Executable-only conversion from a nonnegative machine integer to a
// most-significant-first digit slice. Twenty entries cover a 64-bit int.
digits_of_nonnegative :: proc(n: int, storage: []int) -> (digits: []int, ok: bool) {
	if n < 0 || len(storage) == 0 do return
	rest := n
	count := 0
	for rest > 0 {
		if count >= len(storage) do return nil, false
		storage[count] = rest % 10
		count += 1
		rest /= 10
	}
	if count == 0 {
		storage[0] = 0
		count = 1
	}
	for i in 0..<count / 2 {
		tmp := storage[i]
		storage[i] = storage[count - 1 - i]
		storage[count - 1 - i] = tmp
	}
	return storage[:count], true
}

// Executable-only integer adapters. The verified digit cores above implement
// the actual repetition tests after conversion.
invalid_id_part1 :: proc(n: int) -> bool {
	if n < 0 do return false
	storage: [20]int
	digits, ok := digits_of_nonnegative(n, storage[:])
	if !ok do return false
	return invalid_twice_digits(digits)
}

invalid_id_part2 :: proc(n: int) -> bool {
	if n < 0 do return false
	storage: [20]int
	digits, ok := digits_of_nonnegative(n, storage[:])
	if !ok do return false
	return invalid_repeated_digits(digits)
}

// Executable-only reference aggregation: test every integer in every range.
// This is the honest reading of the puzzle, but its cost is proportional to the
// width of the ranges, so it is kept only as the reference the scalable
// generator below is checked against. Never use it on an official input.
sum_invalid_ids_scan :: proc(ranges: []Id_Range, part_two: bool) -> (result: i64, ok: bool) {
	for r in ranges {
		if r.first < 0 || r.last < r.first do return 0, false
		n := r.first
		for {
			invalid := invalid_id_part2(n) if part_two else invalid_id_part1(n)
			if invalid do result += i64(n)
			if n == r.last do break
			n += 1
		}
	}
	return result, true
}

// The largest decimal length this generator builds. Eighteen digits stay below
// 10^18, so every repeated value and every stride fit in a 64-bit int.
MAX_ID_DIGITS :: 18

pow10 :: proc(k: int) -> (result: int) {
	result = 1
	for _ in 0..<k do result *= 10
	return
}

decimal_digits :: proc(n: int) -> (result: int) {
	result = 1
	for rest := n; rest >= 10; rest /= 10 do result += 1
	return
}

// Sum the invalid IDs of one inclusive range by generating the repeating digit
// strings instead of visiting every integer. For a chunk length c and a length
// L that c divides, every ID is `chunk * stride` with
// `stride = 1 + 10^c + ... + 10^((L/c-1)c)`, and the chunks that can land
// inside the range form one contiguous interval. Because a value such as
// 1111 has several chunk lengths, a set decides each ID once.
//
// The generated value is still filtered by the verified digit cores: the
// generator and the proved predicate must agree, and a disagreement would
// silently drop an ID rather than add a wrong one.
sum_invalid_range :: proc(r: Id_Range, part_two: bool) -> (result: i64, ok: bool) {
	if r.first < 0 || r.last < r.first do return 0, false
	low_length := decimal_digits(r.first)
	high_length := decimal_digits(r.last)
	if high_length > MAX_ID_DIGITS do return 0, false

	seen := make(map[int]struct{})
	defer delete(seen)

	for length in low_length..=high_length {
		for chunk_len in 1..<length {
			if length % chunk_len != 0 do continue
			// Part 1 is exactly two identical halves.
			if !part_two && chunk_len * 2 != length do continue
			repeats := length / chunk_len

			stride := 1
			place := 1
			for _ in 1..<repeats {
				place *= pow10(chunk_len)
				stride += place
			}

			chunk_lo := (r.first + stride - 1) / stride
			if smallest := pow10(chunk_len - 1); chunk_lo < smallest do chunk_lo = smallest
			chunk_hi := r.last / stride
			if largest := pow10(chunk_len) - 1; chunk_hi > largest do chunk_hi = largest
			if chunk_lo > chunk_hi do continue

			for chunk in chunk_lo..=chunk_hi {
				value := chunk * stride
				if value < r.first || value > r.last do continue
				if _, exists := seen[value]; exists do continue
				invalid := invalid_id_part2(value) if part_two else invalid_id_part1(value)
				if !invalid do continue
				seen[value] = {}
				result += i64(value)
			}
		}
	}
	return result, true
}

// Part 1 and part 2 aggregation over every range. The result is exact for any
// range whose endpoints fit in an int and whose decimal length is at most
// MAX_ID_DIGITS.
sum_invalid_ids :: proc(ranges: []Id_Range, part_two: bool) -> (result: i64, ok: bool) {
	for r in ranges {
		value, range_ok := sum_invalid_range(r, part_two)
		if !range_ok do return result, false
		result += value
	}
	return result, true
}

// Executable-only parser for comma-separated first-last ranges. Whitespace,
// including the sample's line wrapping, is ignored around each range and endpoint.
parse_ranges :: proc(input: string) -> (ranges: []Id_Range, ok: bool) {
	if strings.trim_space(input) == "" {
		return []Id_Range{}, true
	}
	pieces := strings.split(input, ",")
	ranges = make([]Id_Range, len(pieces))
	for piece, i in pieces {
		ends := strings.split(strings.trim_space(piece), "-")
		if len(ends) != 2 do return nil, false
		first, first_ok := strconv.parse_int(strings.trim_space(ends[0]), 10)
		last, last_ok := strconv.parse_int(strings.trim_space(ends[1]), 10)
		if !first_ok || !last_ok || first < 0 || last < first do return nil, false
		ranges[i] = Id_Range{first = first, last = last}
	}
	return ranges, true
}
