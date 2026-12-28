package aoc_2025_day01

import "core:strconv"
import "core:strings"

// AoC 2025 Day 1, Secret Entrance.
// A rotation is kept as data rather than text so the mathematical core can be
// checked independently of input parsing. The dial starts at position 50.
Rotation :: struct {
	left: bool,
	clicks: int,
}

/* @Verif
// All predicate arithmetic is exact. The contracts below restrict the inputs
// to the dial's 0..99 positions and nonnegative, bounded click counts.
right_position :: pred(p, clicks: Zahl) -> Zahl {
	p + clicks % 100 if p + clicks % 100 < 100 else p + clicks % 100 - 100
}
left_position :: pred(p, clicks: Zahl) -> Zahl {
	p - clicks % 100 if p >= clicks % 100 else p - clicks % 100 + 100
}
left_offset :: pred(p: Zahl) -> Zahl { 0 if p == 0 else 100 - p }
right_zeroes :: pred(p, clicks: Zahl) -> Zahl { (p + clicks) / 100 }
left_zeroes :: pred(p, clicks: Zahl) -> Zahl { (clicks + left_offset(p)) / 100 }
next_position :: pred(r: Rotation, p: Zahl) -> Zahl {
	left_position(p, Zahl(r.clicks)) if r.left else right_position(p, Zahl(r.clicks))
}
rotation_zeroes :: pred(r: Rotation, p: Zahl) -> Zahl {
	left_zeroes(p, Zahl(r.clicks)) if r.left else right_zeroes(p, Zahl(r.clicks))
}
position_after :: pred(rs: []Rotation, n: int) -> Zahl {
	decreases n
	50 if n <= 0 else next_position(rs[n - 1], position_after(rs, n - 1))
}
landings_after :: pred(rs: []Rotation, n: int) -> Zahl {
	decreases n
	0 if n <= 0 else landings_after(rs, n - 1) + (1 if position_after(rs, n) == 0 else 0)
}
zeroes_after :: pred(rs: []Rotation, n: int) -> Zahl {
	decreases n
	0 if n <= 0 else zeroes_after(rs, n - 1) + rotation_zeroes(rs[n - 1], position_after(rs, n - 1))
}
*/

/* @Verif
requires 0 <= position && position < 100
requires 0 <= clicks && clicks <= 1000
ensures 0 <= result && result < 100
ensures Zahl(result) == right_position(Zahl(position), Zahl(clicks))
*/
rotate_right :: proc(position, clicks: int) -> (result: int) {
	r := clicks % 100
	result = position + r
	if result >= 100 do result -= 100
	return
}

/* @Verif
requires 0 <= position && position < 100
requires 0 <= clicks && clicks <= 1000
ensures 0 <= result && result < 100
ensures Zahl(result) == left_position(Zahl(position), Zahl(clicks))
*/
rotate_left :: proc(position, clicks: int) -> (result: int) {
	r := clicks % 100
	if position >= r {
		result = position - r
	} else {
		result = position - r + 100
	}
	return
}

/* @Verif
requires 0 <= position && position < 100
requires 0 <= clicks && clicks <= 1000
ensures result >= 0 && result <= 10
ensures Zahl(result) == right_zeroes(Zahl(position), Zahl(clicks))
*/
count_right_zeroes :: proc(position, clicks: int) -> (result: int) {
	result = (position + clicks) / 100
	return
}

/* @Verif
requires 0 <= position && position < 100
requires 0 <= clicks && clicks <= 1000
ensures result >= 0 && result <= 11
ensures Zahl(result) == left_zeroes(Zahl(position), Zahl(clicks))
*/
count_left_zeroes :: proc(position, clicks: int) -> (result: int) {
	offset := 0 if position == 0 else 100 - position
	result = (clicks + offset) / 100
	return
}

/* @Verif
requires 0 <= position && position < 100
requires 0 <= r.clicks && r.clicks <= 1000
ensures 0 <= result && result < 100
ensures Zahl(result) == next_position(r, Zahl(position))
*/
apply_rotation :: proc(r: Rotation, position: int) -> (result: int) {
	if r.left do return rotate_left(position, r.clicks)
	return rotate_right(position, r.clicks)
}

/* @Verif
requires 0 <= position && position < 100
requires 0 <= r.clicks && r.clicks <= 1000
ensures result >= 0 && result <= 11
ensures Zahl(result) == rotation_zeroes(r, Zahl(position))
*/
count_rotation_zeroes :: proc(r: Rotation, position: int) -> (result: int) {
	if r.left do return count_left_zeroes(position, r.clicks)
	return count_right_zeroes(position, r.clicks)
}

// Part 1: count only the position after each complete rotation.
/* @Verif
requires len(rs) <= 1000
requires forall k in 0..<len(rs) :: 0 <= rs[k].clicks && rs[k].clicks <= 1000
ensures result >= 0
ensures Zahl(result) == landings_after(rs, len(rs))
*/
count_landings :: proc(rs: []Rotation) -> (result: int) {
	position := 50
	/* @Verif
	invariant 0 <= i && i <= len(rs)
	invariant 0 <= position && position < 100
	invariant Zahl(position) == position_after(rs, i)
	invariant 0 <= result && result <= i
	invariant Zahl(result) == landings_after(rs, i)
	decreases len(rs) - i
	*/
	for i in 0..<len(rs) {
		position = apply_rotation(rs[i], position)
		if position == 0 do result += 1
	}
	return
}

// Part 2: count every individual click that lands on zero, including clicks
// in the middle of a rotation. A rotation starting at zero does not count that
// starting position again; only a click that reaches zero is counted.
/* @Verif
requires len(rs) <= 1000
requires forall k in 0..<len(rs) :: 0 <= rs[k].clicks && rs[k].clicks <= 1000
ensures result >= 0
ensures Zahl(result) == zeroes_after(rs, len(rs))
*/
count_zeroes :: proc(rs: []Rotation) -> (result: int) {
	position := 50
	/* @Verif
	invariant 0 <= i && i <= len(rs)
	invariant 0 <= position && position < 100
	invariant Zahl(position) == position_after(rs, i)
	invariant 0 <= result && result <= 11 * i
	invariant Zahl(result) == zeroes_after(rs, i)
	decreases len(rs) - i
	*/
	for i in 0..<len(rs) {
		result += count_rotation_zeroes(rs[i], position)
		position = apply_rotation(rs[i], position)
	}
	return
}

// Executable-only input adapter. The official input is one L/R rotation per
// line; strings.fields also accepts the sample's whitespace and a final newline.
// The verified contracts above intentionally apply to the bounded mathematical
// core, not to this parser or to unbounded machine-integer inputs.
parse_rotation :: proc(text: string) -> (r: Rotation, ok: bool) {
	if len(text) < 2 do return
	is_left := text[0] == 'L'
	if !is_left && text[0] != 'R' do return
	clicks, parsed := strconv.parse_int(text[1:], 10)
	if !parsed || clicks < 0 do return
	return Rotation{left = is_left, clicks = clicks}, true
}

parse_rotations :: proc(input: string) -> (rs: []Rotation, ok: bool) {
	parts := strings.fields(input)
	rs = make([]Rotation, len(parts))
	for part, i in parts {
		r, good := parse_rotation(part)
		if !good do return nil, false
		rs[i] = r
	}
	return rs, true
}
