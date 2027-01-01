package main

import "core:odin/ast"
import "core:slice"
import "core:strconv"
import "core:unicode/utf8"
import "z3"

/*
A loop over the bytes of a string is a lot easier to prove if they are an array, as for a []u8, so Z3's own strings aren't used. There
are two functions, for the length and the bytes, and it is known what they are for "text" and for a string that is put together
from others, and that s == "text" is the same as being so long and having these bytes.
*/

Strings :: struct {
	length, bytes, text, joined: ^z3.Func_Decl,
	exact: Term, // the same as 'joined', but by Z3's theory of strings
	are_exact, has_parts: bool,
	known: map[Term]bool,
	places: [dynamic]Term,
	texts: map[Term]Value,
	compared, finished: [dynamic][2]Term,
	has_length: Term,
}

// No pattern can have an 'if' in it, like the one in a part of a slice.
with_name :: proc(a: Term) -> Term {
	if !has_case(a) do return a
	name := fresh_constant("name", sort_in(a))
	append(&verifier.marks, equal(name, a))
	return name
}

with_exact_strings :: proc(a: Term) -> Term {
	return replaced_functions(a, {verifier.strings.joined}, {verifier.strings.exact}) if verifier.strings.joined != nil else a
}

// Z3's own strings are hard for it, even if there is almost nothing to know about them. So the attempts that prove something go without
// them, see "smt.string_solver", and only know what is needed most of the time: a + b + c is always a + (b + c).
concat :: proc(left, right: Value) -> Value {
	known := &verifier.strings
	exact :: proc(a, b: Term) -> Term { args := [2]Term{a, b}; return z3.mk_seq_concat(z3_context, 2, &args[0]) }
	a, b := left.ast, right.ast
	empty := (string_literal(`""`) or_else {}).ast
	if a == empty || b == empty do return right if a == empty else left
	_, is_known := known_bytes_of(a)
	_, is_known_too := known_bytes_of(b)
	if verifier.is_small || is_known && is_known_too do return {type = type_string, ast = simplified(exact(a, b)) if is_known && is_known_too else exact(a, b)}
	if known.joined == nil {
		sort := sort_of(type_string)
		known.joined = function("joined!", {sort, sort}, sort)
		x, y, z := fresh_constant("x", sort), fresh_constant("y", sort), fresh_constant("z", sort)
		all := apply(known.joined, apply(known.joined, x, y), z)
		append(&verifier.marks, for_all({x, y, z}, {pattern(all)}, equal(all, apply(known.joined, x, apply(known.joined, y, z)))))
		for pair in ([2]Term{apply(known.joined, x, empty), apply(known.joined, empty, x)}) do append(&verifier.marks, for_all({x}, {pattern(pair)}, equal(pair, x)))
		// So two of them can only be the same if their beginnings and ends are, when one beginning is as long as the other one.
		bytes_of({type = type_string, ast = empty})
		pair, length := apply(known.joined, x, y), apply(known.length, x)
		before, after := function("before!", {sort, int_sort}, sort), function("after!", {sort, int_sort}, sort)
		append(&verifier.marks, for_all({x, y}, {pattern(pair)}, and(and(equal(apply(before, pair, length), x), equal(apply(after, pair, length), y)), equal(apply(known.length, pair), add(length, apply(known.length, y))))))
		known.exact = exact(z3.mk_bound(z3_context, 0, sort), z3.mk_bound(z3_context, 1, sort))
	}
	if is_app_of(a, known.joined) do return concat({type = type_string, ast = argument(a, 0)}, concat({type = type_string, ast = argument(a, 1)}, right))
	return {type = type_string, ast = apply(known.joined, a, b)}
}

// 'a[1:]' is the bytes of a from 1 on, and one is missing. That's only right if there was one: the length of a string is never -1. Where this
// isn't sure it is a string like every other one, with its own bytes and its own length.
bytes_of :: proc(text: Value, sure: ^Bounds = nil) -> Value {
	known := &verifier.strings
	if a, is_from := known.texts[text.ast]; is_from && is_sure(sure, is_length(a.len)) do return a
	type := unique_type({kind = .Slice, element = type_of_sized(8)})
	if known.length == nil {
		known.length = function("length!", {sort_of(type_string)}, int_sort)
		known.bytes = function("bytes!", {sort_of(type_string)}, sort_of(type))
		s := fresh_constant("s", sort_of(type_string))
		length := apply(known.length, s)
		k := fresh_constant("k", int_sort)
		byte := element_at(apply(known.bytes, s), k)
		if !verifier.is_small {
			is_empty := equal(s, (string_literal(`""`) or_else {}).ast)
			known.has_length = for_all({s}, {pattern(length)}, and(is_length(length), equal(equal(length, int_const(0)), is_empty)))
			append(&verifier.marks, known.has_length)
			append(&verifier.marks, for_all({s, k}, {pattern(byte)}, fits_type(type_of_sized(8), byte)))
		}
	}
	value := Value{type = type, ast = apply(known.bytes, text.ast), len = apply(known.length, text.ast)}
	if verifier.is_small do value.len = if_then_else(is_length(value.len), value.len, int_const(0))
	if known.known[text.ast] do return value
	known.known[text.ast] = true
	if bytes, is_known := known_bytes_of(text.ast); is_known {
		append(&verifier.marks, are_bytes(value, bytes))
	} else if is_application(text.ast) && (function_kind(function_of(text.ast)) == z3.OP_SEQ_CONCAT || function_of(text.ast) == known.joined) {
		start, all := int_const(0), with_name(value.ast)
		k := fresh_constant("k", int_sort)
		for i in 0..<argument_count(text.ast) {
			part := bytes_of({type = type_string, ast = argument(text.ast, i)})
			from := element_at(with_name(part.ast), k)
			append(&verifier.marks, for_all({k}, {pattern(from)}, implies(and(at_most(int_const(0), k), less(k, part.len)), equal(element_at(value.ast, add(start, k)), from))))
			whole, end := element_at(all, k), add(start, part.len)
			append(&verifier.marks, for_all({k}, {pattern(whole)}, implies(and(at_most(start, k), less(k, end)), equal(whole, replaced(from, {k}, {sub(k, start)})))))
			start = end
		}
		append(&verifier.marks, equal(value.len, start))
	}
	return value
}

// All that isn't in a string is unknown, but it has to be the same for the same string: a[0:0][0] and a[1:1][0] are both ""[0].
byte_of :: proc(text: Value, index: Term, sure: ^Bounds) -> (byte: Value, reads: [2]Term) {
	bytes := bytes_of(text, sure)
	inside := element_at(bytes.ast, index)
	is_inside := and(at_most(int_const(0), index), less(index, bytes.len))
	if text.ast not_in verifier.strings.texts || is_sure(sure, is_inside) do return {type = type_of_sized(8), ast = inside}, {inside, nil}
	outside := element_at(apply(verifier.strings.bytes, text.ast), index)
	return {type = type_of_sized(8), ast = if_then_else(is_inside, inside, outside)}, {inside, outside}
}

text_from :: proc(a: Value) -> Value {
	known := &verifier.strings
	array := sort_in(a.ast)
	if known.text == nil do known.text = function("text!", {array, int_sort}, sort_of(type_string))
	if known.bytes != nil && is_app_of(a.ast, known.bytes) && simplified(a.len) == apply(known.length, argument(a.ast, 0)) do return {type = type_string, ast = argument(a.ast, 0)}
	text := Value{type = type_string, ast = apply(known.text, a.ast, a.len)}
	if text.ast in known.texts do return text
	if !known.has_parts && !verifier.is_small {
		known.has_parts = true
		// A part of a part is a part of the whole: only the bytes in it matter.
		x, n, m, i := fresh_constant("x", array), fresh_constant("n", int_sort), fresh_constant("m", int_sort), fresh_constant("i", int_sort)
		bytes := bytes_of({type = type_string, ast = apply(known.text, x, n)})
		from := part_functions(array).from
		inner, outer := apply(known.text, apply(from, bytes.ast, i), m), apply(known.text, apply(from, x, i), m)
		is_inside := and(and(at_most(int_const(0), i), at_most(int_const(0), m)), and(at_most(add(i, m), n), is_length(n)))
		append(&verifier.marks, for_all({x, n, m, i}, {pattern(inner)}, implies(is_inside, equal(inner, outer))))
		k := fresh_constant("k", int_sort)
		text, byte := argument(bytes.ast, 0), element_at(bytes.ast, k)
		append(&verifier.marks, for_all({x, n}, {pattern(text)}, implies(is_length(n), equal(bytes.len, n))))
		// x can be any numbers and those in a string are always bytes, so without this 1000 == 232 would be true.
		is_byte := fits_type(type_of_sized(8), element_at(x, k))
		append(&verifier.marks, for_all({x, n, k}, {pattern(byte), pattern(text, element_at(x, k))}, implies(and(and(is_length(n), is_byte), and(at_most(int_const(0), k), less(k, n))), equal(byte, element_at(x, k)))))
		s := fresh_constant("s", sort_of(type_string))
		whole := apply(known.text, apply(known.bytes, s), apply(known.length, s))
		append(&verifier.marks, for_all({s}, {pattern(whole)}, equal(whole, s)))
		some := apply(known.text, apply(from, apply(known.bytes, s), i), n)
		append(&verifier.marks, for_all({s, i, n}, {pattern(some)}, implies(and(equal(i, int_const(0)), equal(n, apply(known.length, s))), equal(some, s))))
		only := element_at(x, int_const(0)) // a number, or bits
		letter, code := function("letter!", {sort_in(only)}, sort_of(type_string)), function("byte!", {sort_of(type_string)}, sort_in(only))
		append(&verifier.marks, for_all({x, n}, {pattern(text)}, implies(and(equal(n, int_const(1)), replaced(is_byte, {k}, {int_const(0)})), and(equal(text, apply(letter, only)), equal(apply(code, text), only)))))
		inner = apply(known.text, bytes.ast, m)
		append(&verifier.marks, for_all({x, n, m}, {pattern(inner)}, implies(replaced(is_inside, {i}, {int_const(0)}), equal(inner, apply(known.text, x, m)))))
	}
	known.texts[text.ast] = {type = unique_type({kind = .Slice, element = type_of_sized(8)}), ast = a.ast, len = a.len}
	if known.has_parts do return text
	name := Value{type = type_string, ast = fresh_constant("text", sort_of(type_string))}
	bytes, k := bytes_of(name), fresh_constant("k", int_sort)
	append(&verifier.marks, equal(name.ast, text.ast))
	element := element_at(bytes.ast, k)
	append(&verifier.marks, implies(is_length(a.len), equal(bytes.len, a.len)))
	append(&verifier.marks, for_all({k}, {pattern(element)}, implies(and(at_most(int_const(0), k), less(k, a.len)), equal(element, element_at(a.ast, k)))))
	return text
}

known_bytes_of :: proc(text: Term) -> (bytes: []u32, ok: bool) {
	if !z3.is_string(z3_context, text) do return
	bytes = make([]u32, z3.get_string_length(z3_context, text))
	if len(bytes) > 0 do z3.get_string_contents(z3_context, text, u32(len(bytes)), raw_data(bytes))
	return bytes, true
}

// "ABC...XYZabc...xyz"[k] is 65 + k if k < 26 else 71 + k. That is a lot easier than an array with 52 elements that are known.
known_byte_at :: proc(text: Value, k: Term) -> (value: Value, ok: bool) {
	MOST_RUNS :: 12
	bytes := known_bytes_of(text.ast) or_return
	if at, is_known := known_number(k); is_known && at >= 0 && int(at) < len(bytes) {
		type := type_of_sized(8)
		return {type = type, ast = known_bits(type, u64(bytes[at]))}, true
	}
	if is_number(k) || len(bytes) == 0 || verifier.has_bits do return
	outside := element_at(apply(verifier.strings.bytes, text.ast), k) if verifier.strings.bytes != nil else int_const(0)
	byte := outside
	runs := 0
	for end := len(bytes); end > 0; {
		start := end - 1
		for start > 0 && bytes[start - 1] + 1 == bytes[start] do start -= 1
		if runs += 1; runs > MOST_RUNS do return
		byte = if_then_else(less(k, int_const(i64(end))), add(k, int_const(i64(bytes[start]) - i64(start))), byte)
		end = start
	}
	return {type = type_of_sized(8), ast = if_then_else(at_most(int_const(0), k), byte, outside)}, true
}

are_bytes :: proc(value: Value, bytes: []u32) -> Term {
	all, type := equal(value.len, int_const(i64(len(bytes)))), type_of_sized(8)
	for byte, i in bytes do all = and(all, equal(element_at(value.ast, int_const(i64(i))), known_bits(type, u64(byte))))
	return all
}

equal_strings :: proc(left, right: Value) -> Term {
	left, right := left.ast, right.ast
	if _, is_known := known_bytes_of(left); is_known do left, right = right, left
	both := [2]Term{left, right}
	if left != right && !slice.contains(verifier.strings.finished[:], both) do add_once(&verifier.strings.compared, both)
	return equal(left, right)
}

finish_strings :: proc() {
	if verifier.strings.length == nil do return
	for both in verifier.strings.compared {
		left, right := bytes_of({type = type_string, ast = both[0]}), Value{type = type_string, ast = both[1]}
		if bytes, is_known := known_bytes_of(both[1]); is_known do append(&verifier.marks, equal(equal(both[0], both[1]), are_bytes(left, bytes)))
		else {
			// two strings with the same bytes are the same one, so there is a first place where others aren't, or only one of them has it
			right = bytes_of(right)
			k := fresh_constant("k", int_sort)
			append(&verifier.strings.places, k)
			is_other := and(and(at_most(int_const(0), k), less(k, left.len)), not(equal(element_at(left.ast, k), element_at(right.ast, k))))
			append(&verifier.marks, or(equal(both[0], both[1]), if_then_else(equal(left.len, right.len), is_other, equal(k, if_then_else(less(left.len, right.len), left.len, right.len)))))
		}
	}
	append(&verifier.strings.finished, ..verifier.strings.compared[:])
	clear(&verifier.strings.compared)
}

rune_literal :: proc(text: string) -> (value: Value, ok: bool) {
	unquoted, _, error := strconv.unquote_string(text)
	if error != nil do return
	char, size := utf8.decode_rune(unquoted)
	return untyped(int_const(i64(char))), size == len(unquoted)
}

print_string :: proc(model: ^z3.Model, value: Value) {
	if verifier.strings.length == nil {
		log("%v", z3.ast_to_string(z3_context, value_in(model, value.ast)))
		return
	}
	SHOWN :: 40
	bytes := bytes_of(value)
	length, _ := strconv.parse_int(number_in(model, bytes.len), 10)
	text: [dynamic]byte
	for i in 0..<min(length, SHOWN) {
		number, _ := strconv.parse_int(number_in(model, element_at(bytes.ast, int_const(i64(i)))), 10)
		append(&text, byte(number))
	}
	log("%q", string(text[:]))
	if length > SHOWN do log("... %d bytes in total", length)
}

is_transmuted :: proc(expression: ^ast.Expr) -> bool {
	cast_, is_cast := strip_parens(expression).derived_expr.(^ast.Type_Cast)
	return is_cast && cast_.tok.kind == .Transmute
}
