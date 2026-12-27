package recursion

import "core:fmt"

// Procedures that call each other. Nothing here says why that comes to an end, odin-prover finds it out for the whole circle.

// Each one calls the other one with less. The parameters don't need the same name.
// @Verif requires n >= 0
// @Verif ensures result == (n % 2 == 0)
is_even :: proc(n: int) -> bool { return true if n == 0 else is_odd(n - 1) }

// @Verif requires m >= 0
// @Verif ensures result == (m % 2 == 1)
is_odd :: proc(m: int) -> bool { return false if m == 0 else is_even(m - 1) }

// A parser for sums and products of digits with brackets. An expression calls a term and that a factor with the same text, only what is in
// the brackets has less of it left.
Text :: struct {
	at, end: int,
}

// @Verif requires p.end == len(text) && 0 <= p.at && p.at <= p.end
// @Verif ensures old(p.at) <= p.at && p.at <= p.end && p.end == old(p.end)
expression :: proc(p: ^Text, text: []u8) -> (value: int) {
	value = term(p, text)
	for p.at < p.end && text[p.at] == '+' {
		p.at += 1
		value += term(p, text)
	}
	return
}

// @Verif requires p.end == len(text) && 0 <= p.at && p.at <= p.end
// @Verif ensures old(p.at) <= p.at && p.at <= p.end && p.end == old(p.end)
term :: proc(p: ^Text, text: []u8) -> (value: int) {
	value = factor(p, text)
	for p.at < p.end && text[p.at] == '*' {
		p.at += 1
		value *= factor(p, text)
	}
	return
}

// @Verif requires p.end == len(text) && 0 <= p.at && p.at <= p.end
// @Verif ensures old(p.at) <= p.at && p.at <= p.end && p.end == old(p.end)
factor :: proc(p: ^Text, text: []u8) -> (value: int) {
	if p.at == p.end do return 0
	letter := text[p.at]
	p.at += 1
	if letter != '(' do return int(letter) - '0'
	value = expression(p, text)
	if p.at < p.end && text[p.at] == ')' do p.at += 1
	return
}

main :: proc() {
	assert(is_even(10) && !is_even(7) && is_odd(7) && !is_odd(0))
	calculate :: proc(text: string) -> int {
		p := Text{0, len(text)}
		return expression(&p, transmute([]u8)text)
	}
	assert(calculate("1+2*3") == 7)
	assert(calculate("(1+2)*3") == 9)
	assert(calculate("2*(3+4*(1+1))+5") == 27)
	assert(calculate("") == 0)
	assert(count_shape(&Group{3, &Group{nil, nil}}) == 1)
	fmt.println("ok")
}

/* @Verif
one_of_them :: lemma(n: int) { requires n >= 0 ensures is_even(n) != is_odd(n) }
next_is_other :: lemma(n: int) { requires n >= 0 && n < max(int) ensures is_even(n + 1) == is_odd(n) }
*/

// Two trees that have each other in them
Shape :: union {
	int,
	^Group,
}

Group :: struct {
	first: Shape,
	rest:  ^Group,
}

// @Verif ensures result >= 0
count_shape :: proc(s: Shape) -> (count: int) {
	switch part in s {
	case int: return 1
	case ^Group: return count_group(part)
	}
	return 0
}

// @Verif ensures result >= 0
count_group :: proc(g: ^Group) -> int {
	if g == nil do return 0
	return max(count_shape(g.first), count_group(g.rest))
}
