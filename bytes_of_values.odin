package main

import "core:odin/ast"
import "core:strings"
import "z3"

/*
A transmute reads the same bytes as another type. In memory a value is one long row of bits, where the first element of an array and the first byte
of a number are the lowest ones, as on every computer that Odin is used on.

	Word :: struct #raw_union { number: u32, parts: [4]u8 }
	Flags :: bit_field u8 { kind: u8 | 3, size: u8 | 5 }

Both of these are such a row for Z3, and the fields are only names for some of the bits in it. So whoever changes one of them changes what the
others read from there, and there is no value of them that isn't possible in Odin.
*/

MOST_BITS_IN_A_ROW :: 1024

Bits_Of_Field :: struct { from, count: int }

// 0 if it isn't known, or if it could be another one in a build. In a struct there may be nothing between the fields, so they all have the same size.
size_in_bits :: proc(type: ^Type) -> (size: int) {
	#partial switch type.kind {
	case .Int: if type.range == .Int do return 64
	case .Sized, .Row: return type.length
	case .Real: return max(type.length, 0)
	case .Array: if !type.is_matrix do size = type.length * size_in_bits(type.element)
	case .Record: for field, i in type.record.fields {
		one := size_in_bits(field.type)
		if one == 0 || i > 0 && one != size_in_bits(type.record.fields[0].type) do return 0
		size += one
	}
	}
	return size if size <= MOST_BITS_IN_A_ROW else 0
}

// The ones from there on
some_bits :: proc(row: Term, from, count: int) -> Term {
	return row if from == 0 && count == int(z3.get_bv_sort_size(z3_context, sort_in(row))) else z3.mk_extract(z3_context, u32(from + count - 1), u32(from), row)
}

// What is above and what is below, where both can be nil
joined_bits :: proc(high, low: Term) -> Term { return z3.mk_concat(z3_context, high, low) if high != nil && low != nil else high if high != nil else low }

bits_of :: proc(value: Value) -> (row: Term, ok: bool) {
	size := size_in_bits(value.type)
	if value.kind == .Row do return value.ast, true
	if size == 0 || !with_bits_only() do return
	#partial switch value.kind {
	case .Int: return int_to_bits(value.ast, type_of_sized(64, true)), true
	case .Sized: return value.ast, true
	case .Real: return (float_bits(value, type_of_sized(size)) or_return).ast, true
	case .Array: for i in 0..<value.length do row = joined_bits(bits_of(as_int({type = value.element, ast = element_at(value.ast, int_const(i64(i)))})) or_return, row)
	case .Record: for field in fields_of(value) do row = joined_bits(bits_of(field) or_return, row)
	}
	return row, row != nil
}

from_bits :: proc(type: ^Type, row: Term) -> (value: Value, ok: bool) {
	if type.kind == .Row do return {type = type, ast = row}, true
	if !with_bits_only() do return
	#partial switch type.kind {
	case .Int: return int_value(bits_to_int(row, true)), true
	case .Sized: return bits_value(type, row), true
	case .Real: return float_bits(bits_value(type_of_sized(type.length), row), type)
	case .Array:
		value = zero(type)
		size := size_in_bits(type.element)
		for i in 0..<type.length do value.ast = with_element(value.ast, int_const(i64(i)), stored(type.element, from_bits(type.element, some_bits(row, i * size, size)) or_return))
		return value, true
	case .Record:
		fields := make([]Value, len(type.record.fields))
		size := size_in_bits(type) / max(len(fields), 1)
		for &field, i in fields do field = from_bits(type.record.fields[i].type, some_bits(row, i * size, size)) or_return
		return make_struct(type, fields), true
	}
	return
}

transmuted :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	if value.type == type do return value, true
	if size := size_in_bits(type); size > 0 && size == size_in_bits(value.type) do return from_bits(type, bits_of(value) or_return)
	is_set :: proc(type: ^Type) -> bool { return type.kind == .Sized || type.kind == .Bit_Set }
	if !is_set(value.type) || !is_set(type) || value.length != type.length || !with_bits_only() do return
	return bits_value(type, value.ast), true
}

// Before the next try nobody knows what is in there, see with_bits_only().
read_bits_of_field :: proc(whole: Value, position: int) -> (field: Value) {
	type, place := whole.record.fields[position].type, whole.record.places[position]
	unknown := Value{type = type, ast = fresh_constant("bits", sort_of(type))}
	row := some_bits(whole.ast, place.from, place.count)
	#partial switch type.kind {
	case .Bool: return bool_value(not(equal(row, z3.mk_unsigned_int64(z3_context, 0, sort_in(row)))))
	case .Int, .Sized: return from_bits(type, resize_bits(row, place.count, size_in_bits(type), type.kind == .Int || type.is_signed)) or_else unknown
	}
	return from_bits(type, row) or_else unknown
}

write_bits_of_field :: proc(whole: Value, position: int, new_value: Value) -> Value {
	place := whole.record.places[position]
	whole := whole
	written: Term
	if new_value.kind == .Bool {
		sort := z3.mk_bv_sort(z3_context, u32(place.count))
		written = if_then_else(new_value.ast, z3.mk_unsigned_int64(z3_context, 1, sort), z3.mk_unsigned_int64(z3_context, 0, sort))
	} else {
		row, ok := bits_of(new_value)
		if !ok do return {type = whole.type, ast = fresh_constant("bits", sort_of(whole.type))}
		written = some_bits(row, 0, place.count) // what has more bits loses the others
	}
	end := place.from + place.count
	above := some_bits(whole.ast, end, whole.type.length - end) if end < whole.type.length else nil
	below := some_bits(whole.ast, 0, place.from) if place.from > 0 else nil
	whole.ast = joined_bits(above, joined_bits(written, below))
	return whole
}

// Of a struct, and of a row
has_fields :: proc(type: ^Type) -> bool { return type != nil && (type.kind == .Record || type.kind == .Row) }

with_field :: proc(whole: Value, position: int, new_value: Value) -> Value {
	if whole.kind == .Row do return write_bits_of_field(whole, position, new_value)
	fields := fields_of(whole)
	fields[position] = new_value
	return make_struct(whole.type, fields)
}

read_bit_field :: proc(record: ^Record, type: ^ast.Bit_Field_Type) -> (ok: bool) {
	backing := read_type(type.backing_type, type.pos) or_return
	record.length = size_in_bits(backing)
	record.fields, record.places = make([]Param, len(type.fields)), make([]Bits_Of_Field, len(type.fields))
	at := 0
	for field, i in type.fields {
		its := read_type(field.type, field.pos) or_else nil
		count := int(known_number(constant(field.bit_size).ast) or_else 0)
		if its == nil || its.kind != .Bool && !is_integer_type(its) || count <= 0 || its.kind != .Bool && count > size_in_bits(its) {
			record.unsupported_field, record.unsupported_why = strings.clone(plain_name(field.name)), "only numbers and bools can be in a bit_field"
			return
		}
		record.fields[i], record.places[i] = {plain_name(field.name), its}, {at, count}
		at += count
	}
	return record.length > 0 && at <= record.length
}

// The fields of a #raw_union all begin at the same bit.
read_raw_union :: proc(record: ^Record) -> (ok: bool) {
	record.places = make([]Bits_Of_Field, len(record.fields))
	for field, i in record.fields {
		record.places[i].count = size_in_bits(field.type)
		record.length = max(record.length, record.places[i].count)
		if record.places[i].count > 0 do continue
		record.unsupported_field, record.unsupported_why = field.name, "only numbers and arrays of them can be in a #raw_union"
		return
	}
	return record.length > 0
}
