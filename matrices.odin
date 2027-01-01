package main

import "core:odin/ast"
import "core:odin/tokenizer"
import "core:slice"
import "core:strings"
import "z3"

/*
	m: matrix[2, 3]int	an array of its columns, like in memory, so m[1] is the second column and m[i, j] is m[j][i]
	z: complex64		a struct with the two parts, which nobody can ask for by their names

The product of two matrices of floats isn't here: Odin is free to round a * b + c only once, and does it on some computers.
*/

matrix_type :: proc(t: ^ast.Matrix_Type, pos: tokenizer.Pos) -> (type: ^Type, ok: bool) {
	element := read_type(t.elem, pos) or_return
	rows, columns := known_number(constant(t.row_count).ast) or_return, known_number(constant(t.column_count).ast) or_return
	if !is_integer_type(element) && element.kind != .Real do return
	return unique_type({kind = .Array, is_matrix = true, length = int(columns), element = unique_type({kind = .Array, element = element, length = int(rows)})}), true
}

is_matrix :: proc(value: Value) -> bool { return value.type != nil && value.kind == .Array && value.type.is_matrix }

// After this everything that knows arrays knows m[i, j] too. The text stays the same, and that is what messages show. And x->f(y) is
// x.f(x, y), or x.f(&x, y) if f wants a pointer, see with_self().
write_short_forms :: proc(tree: ^ast.File) {
	for declaration in tree.decls do for e in find_all(declaration, ^ast.Selector_Call_Expr) {
		self := ast.new(ast.Unary_Expr, e.call.expr.pos, e.call.expr.end)
		self.expr = strip_parens(e.call.expr).derived_expr.(^ast.Selector_Expr).expr
		self.pos, self.end = self.expr.pos, self.expr.end
		self.op = {kind = .And, text = ARROW, pos = self.pos}
		e.call.args = slice.concatenate([][]^ast.Expr{{self}, e.call.args})
		e.derived_expr, e.derived = e.call, e.call
	}
	for declaration in tree.decls do for e in find_all(declaration, ^ast.Matrix_Index_Expr) {
		column, element := ast.new(ast.Index_Expr, e.pos, e.end), ast.new(ast.Index_Expr, e.pos, e.end)
		column.expr, column.open, column.index, column.close = e.expr, e.open, e.column_index, e.close
		element.expr, element.open, element.index, element.close = column, e.open, e.row_index, e.close
		e.derived_expr, e.derived = element, element
	}
}

// The elements are written row by row.
matrix_literal :: proc(lit: ^ast.Comp_Lit, type: ^Type, state: ^State) -> (value: Value, ok: bool) {
	value = zero(type)
	if len(lit.elems) != 0 && len(lit.elems) != type.length * type.element.length do return {}, unsupported(lit.pos, "%d elements for %s", len(lit.elems), text_of_type(type))
	for elem, i in lit.elems {
		if _, is_named := elem.derived_expr.(^ast.Field_Value); is_named do return {}, unsupported(elem.pos, "a place for an element of a matrix")
		item := evaluate_as(elem, state, type.element.element, false) or_return
		value = with_change(value, {{index = int_const(i64(i % type.length))}, {index = int_const(i64(i / type.length))}}, item)
	}
	return value, true
}

// A vector is a column on the right side and a row on the left one.
matrix_product :: proc(left, right: Value) -> (value: Value, ok: bool) {
	at :: proc(value: Value, row, column: int, is_row: bool) -> Value {
		if is_matrix(value) do return element_or_all(element_or_all(value, column), row)
		return element_or_all(value, column if is_row else row)
	}
	if left.kind != .Array || right.kind != .Array do return
	size_of_side :: proc(value: Value, is_row: bool) -> (rows, columns: int) {
		if is_matrix(value) do return value.type.element.length, value.length
		return 1 if is_row else value.length, value.length if is_row else 1
	}
	rows, inside := size_of_side(left, true)
	other, columns := size_of_side(right, false)
	element := left.type.element.element if is_matrix(left) else left.type.element
	if inside != other || element != (right.type.element.element if is_matrix(right) else right.type.element) || element.kind == .Real || rows * columns * inside > 2 * MOST_IN_VECTOR do return
	column_type := unique_type({kind = .Array, element = element, length = rows})
	result := zero(unique_type({kind = .Array, element = column_type, length = columns, is_matrix = true}))
	for j in 0..<columns do for i in 0..<rows {
		sum := binary(.Mul, at(left, i, 0, true), at(right, 0, j, false)) or_return
		for k in 1..<inside do sum = binary(.Add, sum, binary(.Mul, at(left, i, k, true), at(right, k, j, false)) or_return) or_return
		result = with_change(result, {{index = int_const(i64(j))}, {index = int_const(i64(i))}}, sum)
	}
	if is_matrix(left) && is_matrix(right) do return result, true
	if is_matrix(left) do return element_or_all(result, 0), true
	vector := zero(unique_type({kind = .Array, element = element, length = columns}))
	for j in 0..<columns do vector.ast = with_element(vector.ast, int_const(i64(j)), element_or_all(element_or_all(result, j), 0).ast)
	return vector, true
}

/*
COMPLEX NUMBERS

Two floats in a struct, and everything is calculated with these as Odin does it, so all that is known about rounding and about NaN is true for them
too. 'Complex' is to complex64 what 'Real' is to f32: it has two Reals, exists only in clauses, and a #Real calculates with it. 2i has parts without
a type, like 2.0.
*/
complex_type :: proc(name: string) -> ^Type {
	record := verifier.records[name]
	if record == nil {
		part: ^Type
		switch name {
		case "complex32":  part = type_f16
		case "complex64":  part = type_f32
		case "complex128": part = type_f64
		case "complex":    part = type_written
		case EXACT_COMPLEX: part = type_real
		case: return nil
		}
		record = new_clone(Record{name = strings.clone(name), declared_name = strings.clone(name), complete = true, is_complex = true, fields = slice.clone([]Param{{"real", part}, {"imag", part}})})
		verifier.records[record.name] = record
		append(&verifier.records_in_order, record)
	}
	return type_of_record(record)
}

EXACT_COMPLEX :: "Complex"

is_complex :: proc(type: ^Type) -> bool { return type != nil && type.kind == .Record && type.record.is_complex }
part_of_complex :: proc(type: ^Type) -> ^Type { return type.record.fields[0].type if is_complex(type) else type }

complex_literal :: proc(text: string) -> (value: Value, ok: bool) {
	number := text[:len(text)-1]
	part := float_literal(number) or_else (int_literal(number) or_return)
	return make_struct(complex_type("complex"), {to_real(untyped(int_const(0)), type_written) or_return, to_real(part, type_written) or_return}), true
}

to_complex :: proc(value: Value, type: ^Type) -> (converted: Value, ok: bool) {
	part := part_of_complex(type)
	if is_complex(value.type) {
		x, y := to_real(get_field(value, 0), part) or_return, to_real(get_field(value, 1), part) or_return
		return make_struct(type, {x, y}), true
	}
	if value.type == nil || !value.is_untyped && value.type != type_written && part != type_real do return
	return make_struct(type, {to_real(value, part) or_return, zero(part)}), true
}

calculate_complex :: proc(op: tokenizer.Token_Kind, left, right: Value) -> (value: Value, ok: bool) {
	left, right := left, right
	if left.type != right.type {
		type := complex_type("complex")
		for value in ([2]Value{left, right}) do if is_complex(value.type) && part_of_complex(value.type) != type_written do type = value.type
		if left.type == type_real || right.type == type_real do type = complex_type(EXACT_COMPLEX)
		left, right = to_complex(left, type) or_return, to_complex(right, type) or_return
	}
	a, b, c, d := get_field(left, 0), get_field(left, 1), get_field(right, 0), get_field(right, 1)
	#partial switch op {
	case .Add, .Sub: return make_struct(left.type, {binary(op, a, c) or_return, binary(op, b, d) or_return}), true
	case .Mul:
		x := binary(.Sub, binary(.Mul, a, c) or_return, binary(.Mul, b, d) or_return) or_return
		y := binary(.Add, binary(.Mul, b, c) or_return, binary(.Mul, a, d) or_return) or_return
		return make_struct(left.type, {x, y}), true
	case .Quo:
		if part_of_complex(left.type) == type_written do return
		if part_of_complex(left.type) == type_real {
			size := binary(.Add, binary(.Mul, c, c) or_return, binary(.Mul, d, d) or_return) or_return
			x := binary(.Add, binary(.Mul, a, c) or_return, binary(.Mul, b, d) or_return) or_return
			y := binary(.Sub, binary(.Mul, b, c) or_return, binary(.Mul, a, d) or_return) or_return
			return make_struct(left.type, {binary(.Quo, x, size) or_return, binary(.Quo, y, size) or_return}), true
		}
		return quotient_in_odin(left.type, a, b, c, d)
	case .Cmp_Eq, .Not_Eq: return same_or_not(op, and((binary(.Cmp_Eq, a, c) or_return).ast, (binary(.Cmp_Eq, b, d) or_return).ast))
	}
	return
}

// This is quo_complex64 of base:runtime. It divides by the larger one of c and d, and for a complex32 it calculates with f32.
quotient_in_odin :: proc(type: ^Type, a, b, c, d: Value) -> (value: Value, ok: bool) {
	parts := [4]Value{a, b, c, d}
	part := type_f32 if part_of_complex(type) == type_f16 else part_of_complex(type)
	for &one in parts do one = convert_real(one, part) or_return
	a, b, c, d := parts[0], parts[1], parts[2], parts[3]
	divided :: proc(a, b, c, d: Value, is_by_real: bool) -> (x, y: Value, ok: bool) {
		first, second := (c if is_by_real else d), (d if is_by_real else c)
		ratio := binary(.Quo, second, first) or_return
		by := binary(.Add, first, binary(.Mul, ratio, second) or_return) or_return
		if is_by_real {
			x = binary(.Add, a, binary(.Mul, b, ratio) or_return) or_return
			y = binary(.Sub, b, binary(.Mul, a, ratio) or_return) or_return
		} else {
			x = binary(.Add, binary(.Mul, a, ratio) or_return, b) or_return
			y = binary(.Sub, binary(.Mul, b, ratio) or_return, a) or_return
		}
		return binary(.Quo, x, by) or_return, binary(.Quo, y, by) or_return, true
	}
	is_by_real := binary(.Gt_Eq, size_of_real(c) or_return, size_of_real(d) or_return) or_return
	x, y: Value
	if is_by_real.ast == false_formula do x, y = divided(a, b, c, d, false) or_return
	else if is_by_real.ast == true_formula do x, y = divided(a, b, c, d, true) or_return
	else {
		count := len(verifier.roundings)
		x1, y1 := divided(a, b, c, d, true) or_return
		middle := len(verifier.roundings)
		x2, y2 := divided(a, b, c, d, false) or_return
		// Only one of them happens, so nothing is known about what the other one is calculated from.
		for &rounding, i in verifier.roundings[count:] {
			condition := is_by_real.ast if count + i < middle else not(is_by_real.ast)
			rounding = {exact = if_then_else(condition, rounding.exact, real_zero()), bits = rounding.bits}
		}
		x, y = chosen(is_by_real, x1, x2), chosen(is_by_real, y1, y2)
	}
	return make_struct(type, {convert_real(x, part_of_complex(type)) or_return, convert_real(y, part_of_complex(type)) or_return}), true
}

chosen :: proc(condition, then, otherwise: Value) -> Value { return {type = then.type, ast = if_then_else(condition.ast, then.ast, otherwise.ast)} }
size_of_real :: proc(a: Value) -> (size: Value, ok: bool) { size, _, ok = built_in_of_reals("abs", {a}); return }

// This is abs_complex64. An exact one is the root of x^2 + y^2, and nothing else.
size_of_complex :: proc(z: Value) -> (size: Value, ok: bool) {
	x, y := get_field(z, 0), get_field(z, 1)
	part := part_of_complex(z.type)
	if part == type_written do return
	if part == type_real {
		size, _, ok = exact_function("sqrt", {binary(.Add, binary(.Mul, x, x) or_return, binary(.Mul, y, y) or_return) or_return})
		return
	}
	if part == type_f16 do return // it is calculated as an f32, and nobody has needed it yet
	p, q := size_of_real(x) or_return, size_of_real(y) or_return
	is_less := binary(.Lt, p, q) or_return
	p, q = chosen(is_less, q, p), chosen(is_less, p, q)
	is_zero := binary(.Cmp_Eq, p, zero(part)) or_return
	none := binary(.Add, p, q) or_return if ieee_float(part) || verifier.is_guarded else zero(part) // q may be a NaN
	if is_zero.ast == true_formula do return none, true
	count := len(verifier.roundings)
	ratio := binary(.Quo, q, p) or_return
	one := to_real(untyped(int_const(1)), part) or_return
	sum := binary(.Add, one, binary(.Mul, ratio, ratio) or_return) or_return
	root := Value{type = part}
	if ieee_float(part) do root.ast = z3.mk_fpa_sqrt(z3_context, ieee_rounding(), sum.ast)
	else {
		exact, _, _ := exact_function("sqrt", {sum})
		root = convert_real(exact, part) or_return
	}
	size = binary(.Mul, p, root) or_return
	for &rounding in verifier.roundings[count:] do rounding = {exact = if_then_else(is_zero.ast, real_zero(), rounding.exact), bits = rounding.bits}
	size = chosen(is_zero, none, size)
	if ieee_float(part) { // one infinite part is enough, also beside a NaN
		is_infinite := or(z3.mk_fpa_is_infinite(z3_context, x.ast), z3.mk_fpa_is_infinite(z3_context, y.ast))
		size.ast = if_then_else(is_infinite, z3.mk_fpa_inf(z3_context, sort_of(part), false), size.ast)
	}
	return size, true
}

// real(z), imag(z), conj(z), abs(z) and complex(a, b)
built_in_of_complex :: proc(name: string, arguments: []Value) -> (value: Value, known, ok: bool) {
	switch name {
	case "real", "imag":
		if len(arguments) != 1 || !is_complex(arguments[0].type) do return {}, true, false
		return get_field(arguments[0], 0 if name == "real" else 1), true, true
	case "conj":
		if len(arguments) != 1 || !is_complex(arguments[0].type) do return {}, true, false
		return make_struct(arguments[0].type, {get_field(arguments[0], 0), unary(.Sub, get_field(arguments[0], 1)) or_else {}}), true, true
	case "abs":
		if len(arguments) != 1 || !is_complex(arguments[0].type) do return
		value, ok = size_of_complex(arguments[0])
		return value, true, ok
	case "complex":
		if len(arguments) != 2 do return {}, true, false
		parts := [2]Value{arguments[0], arguments[1]}
		for &part in parts do if part.kind != .Real do part = to_real(part, type_written) or_else part
		x, y, are_same := same_reals(parts[0], parts[1])
		if !are_same do return {}, true, false
		for kind in ([]string{"complex32", "complex64", "complex128", "complex", EXACT_COMPLEX}) do if type := complex_type(kind); type.record.fields[0].type == x.type do return make_struct(type, {x, y}), true, true
		return {}, true, false
	}
	return
}
