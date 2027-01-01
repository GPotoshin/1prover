package main

import "core:fmt"
import "core:odin/ast"
import "z3"

/*
A map in the code is a struct that nobody sees, with two arrays: which keys are there, and what belongs to them. So a pointer to a map, old(m)
and a loop that changes a map are nothing new. m[k] is zero if k isn't there, as in Odin.

Two variables could be the same map, and then a change of one would change the other. So a map can't be copied, or be a part of something else.
*/

IS_THERE, BELONGS :: 0, 1

is_map :: proc(value: Value) -> bool { return value.type != nil && is_map_type(value.type) }
is_map_type :: proc(type: ^Type) -> bool { return type != nil && (type.kind == .Record || type.kind == .Pointer) && type.record != nil && type.record.is_map }

map_of :: proc(element: ^Type, key: ^Type = nil) -> ^Type {
	key := key if key != type_int else nil
	name := fmt.tprintf("map[%s]%s", text_of_type(key) if key != nil else "int", text_of_type(element))
	if record, is_known := verifier.records[name]; is_known do return type_of_record(record)
	record := new(Record)
	record.name = fmt.aprint(name)
	record.declared_name, record.is_map, record.complete = record.name, true, true
	record.fields = make([]Param, 2)
	record.fields[IS_THERE] = {"is_there", unique_type({kind = .Map, element = type_bool, key = key})}
	record.fields[BELONGS] = {"belongs", unique_type({kind = .Map, element = element, key = key})}
	verifier.records[record.name] = record
	append(&verifier.records_in_order, record)
	return type_of_record(record)
}

// Two keys have to be the same for Z3 if they are for Odin. An array for Z3 goes on behind its last element, NaN isn't itself, and two
// pointers can be different with the same behind them.
can_be_key :: proc(type: ^Type) -> bool { return !has_inside(type, {.Array, .Real, .Pointer, .Slice, .Map, .Union, .Unknown, .Procedure}) }

read_map_type :: proc(type: ^ast.Map_Type) -> ^Type {
	if verifier.reading > 0 do return nil
	key := read_type(type.key, type.pos) or_else nil
	if key == nil || !can_be_key(key) do return nil
	element := read_element(type.value, type.pos) or_else nil
	return map_of(element, key) if element != nil && element.kind != .Unknown else nil
}

// In a package with maps in its code map[int]T is one of them in the clauses too. Without them it is a slice that has no length.
has_maps_in_code :: proc() -> bool {
	if !verifier.looked_for_maps do for theorem in verifier.procs do if theorem.lit != nil do verifier.has_maps ||= len(find_all(theorem.lit, ^ast.Map_Type)) > 0
	verifier.looked_for_maps = true
	return verifier.has_maps
}

has_no_keys :: proc(whole: Value) -> Term {
	is_there := get_field(whole, IS_THERE)
	return equal(is_there.ast, zero(is_there.type).ast)
}

is_key :: proc(whole: Value, key: Term) -> Term { return element_at(get_field(whole, IS_THERE).ast, key) }

element_of_map :: proc(whole: Value, key: Term) -> Value {
	belongs := get_field(whole, BELONGS)
	element := as_int({type = belongs.type.element, ast = element_at(belongs.ast, key)})
	return choose(bool_value(is_key(whole, key)), element, zero(element.type)) or_else element
}

with_key :: proc(whole: Value, key: Term, element: Value) -> Value {
	fields := fields_of(whole)
	fields[IS_THERE].ast = with_element(fields[IS_THERE].ast, key, true_formula)
	fields[BELONGS].ast = with_element(fields[BELONGS].ast, key, stored(fields[BELONGS].type.element, element))
	return make_struct(whole.type, fields)
}

without_key :: proc(whole: Value, key: Term) -> Value {
	fields := fields_of(whole)
	fields[IS_THERE].ast = with_element(fields[IS_THERE].ast, key, false_formula)
	return make_struct(whole.type, fields)
}

/*
len(m) is a function of the set of keys, and its rules are only there if somebody asks for it. The rules are only for sets that are finite, and
every map has one. For all sets of ints they would contradict each other: one can take away a key from an infinite one as often as one wants.
*/
Key_Functions :: struct { sort: ^z3.Sort, count, is_finite, some: ^z3.Func_Decl }

number_of_keys :: proc(whole: Value) -> Term {
	is_there := get_field(whole if whole.kind == .Record else behind(whole), IS_THERE)
	functions: ^Key_Functions
	for &known in verifier.key_functions do if known.sort == sort_of(is_there.type) do functions = &known
	if functions == nil {
		name, sort := fmt.tprintf("keys%d", len(verifier.key_functions)), sort_of(is_there.type)
		append(&verifier.key_functions, Key_Functions {
			sort      = sort,
			count     = function(fmt.tprintf("%s!count", name), {sort}, int_sort),
			is_finite = function(fmt.tprintf("%s!is_finite", name), {sort}, bool_sort),
			some      = function(fmt.tprintf("%s!some", name), {sort}, sort_of(key_of(is_there.type))),
		})
		functions = &verifier.key_functions[len(verifier.key_functions)-1]
		s, k := fresh_constant("s", sort), fresh_constant("k", sort_of(key_of(is_there.type)))
		count := apply(functions.count, s)
		add_once(&verifier.facts_about_keys, for_all({s}, {pattern(count)}, implies(apply(functions.is_finite, s), and(is_length(count), and(
			equal(equal(count, int_const(0)), equal(s, zero(is_there.type).ast)), implies(less(int_const(0), count), element_at(s, apply(functions.some, s))))))))
		for is_added in ([2]bool{true, false}) {
			after := with_element(s, k, true_formula if is_added else false_formula)
			change := if_then_else(element_at(s, k), int_const(0), int_const(1)) if is_added else if_then_else(element_at(s, k), int_const(-1), int_const(0))
			add_once(&verifier.facts_about_keys, for_all({s, k}, {pattern(apply(functions.count, after))}, implies(apply(functions.is_finite, s), and(
				apply(functions.is_finite, after), equal(apply(functions.count, after), add(count, change))))))
		}
	}
	// What is put into a map or taken out doesn't have to be said again, see the rules.
	before := is_there.ast
	for is_operation(before, z3.OP_STORE) do before = argument(before, 0)
	add_once(&verifier.facts_about_keys, apply(functions.is_finite, before))
	return apply(functions.count, is_there.ast)
}

// The map in m[k], also if m is a pointer to it, or nothing if this is something else.
map_in_code :: proc(expression: ^ast.Expr, state: ^State) -> (whole: Value, is_one: bool, ok: bool) {
	name := plain_name(expression)
	if behind, is_behind := strip_parens(expression).derived_expr.(^ast.Deref_Expr); is_behind do name = plain_name(behind.expr)
	if known := lookup(state.env[:], name); name == "" || known == nil || !is_map(known.value) do return {}, false, true
	whole = lookup(state.env[:], name).value
	if is_gone(whole) do return {}, false, unsupported(expression.pos, ABOUT_GONE, name)
	if whole.kind != .Pointer do return whole, true, true
	has_to_hold(state, not(is_nil(whole)), expression.pos.line, fmt.tprintf("the pointer '%s' to a map is nil", name))
	return behind(whole), true, true
}

key_in_code :: proc(expression: ^ast.Expr, type: ^Type, state: ^State) -> (key: Term, ok: bool) {
	return as_key(evaluate(expression, state) or_return, type) or_return, true
}

as_key :: proc(value: Value, type: ^Type) -> (key: Term, ok: bool) {
	fitting := coerce(value, key_of(type.record.fields[IS_THERE].type)) or_return
	return stored(fitting.type, fitting), true
}

make_map :: proc(lit: ^ast.Comp_Lit, type: ^Type, state: ^State) -> (whole: Value, ok: bool) {
	whole = zero(type)
	for elem in lit.elems {
		pair := elem.derived_expr.(^ast.Field_Value) or_else nil
		if pair == nil do return {}, unsupported(elem.pos, "an element of a map without a key")
		key := key_in_code(pair.field, type, state) or_return
		whole = with_key(whole, key, evaluate_as(pair.value, state, type.record.fields[BELONGS].type.element, false) or_return)
	}
	return whole, true
}

// Nobody else may have the map that gets into a variable, or is returned.
must_be_only_one :: proc(source: ^ast.Expr, value: Value, is_returned := false) -> (ok: bool) {
	if !is_map(value) || value.kind == .Pointer do return true
	#partial switch _ in strip_parens(source).derived_expr {
	case ^ast.Call_Expr, ^ast.Comp_Lit: return true
	}
	if is_returned do return unsupported(source.pos, "returning %s, which somebody else has too, and only a new map or a local one", quoted(source))
	return unsupported(source.pos, "a copy of a map (a change of one would be a change of the other too)")
}

print_map :: proc(model: ^z3.Model, whole: Value, depth: int) {
	SHOWN :: 6
	keys: [dynamic]Term
	rest := value_in(model, get_field(whole, IS_THERE).ast)
	for ; is_operation(rest, z3.OP_STORE); rest = argument(rest, 0) do add_once(&keys, argument(rest, 1))
	log("map{{")
	shown := 0
	for key in keys do if value_in(model, is_key(whole, key)) == true_formula && shown < SHOWN {
		log(", " if shown > 0 else "")
		if type := key_of(get_field(whole, IS_THERE).type); type.kind == .Int do log("%s", number_in(model, key))
		else do print_value(model, {type = type, ast = key}, depth + 1)
		log(" = ")
		print_value(model, element_of_map(whole, key), depth + 1)
		shown += 1
	}
	if is_operation(rest, z3.OP_CONST_ARRAY) && argument(rest, 0) == true_formula do log(", and every other key" if shown > 0 else "every key")
	log("}}")
}

delete_key_of :: proc(call: ^ast.Call_Expr, state: ^State) -> (ok: bool) {
	if len(call.args) != 2 do return unsupported(call.pos, "this delete_key")
	place, is_place := pointed_at(call.args[0], state)
	if !is_place || !is_map(value_of_target(state.env[place.variable].value, place.path)) do return unsupported(call.pos, "delete_key with anything but a pointer to a local map")
	whole := value_of_target(state.env[place.variable].value, place.path)
	key := key_in_code(call.args[1], whole.type, state) or_return
	change_place(state, place, without_key(whole, key), call.pos.line, in_place(inside_of(place, {is_key = true, index = key})))
	return true
}

// 'forall n in m :: ...' is about all keys of a map. The parser made 'forall #n in 0..<len(m) :: ... m[#n] ...' out of it, because it can't know
// that this isn't a slice.
over_keys :: proc(node: ^Ast_Node, scope: ^Scope) -> ^Ast_Node {
	Keys :: struct {
		index, key: string,
		whole: ^Ast_Node,
		type: string,
	}
	node := node
	for var, i in variables_of(node) do if var.type_name.name == IN_RANGE && len(var.text) > 1 && var.text[0] == '#' && last(var).text == "len" && len(last(var).children) == 1 {
		whole := first(last(var))
		position := position_in_log()
		value, ok := evaluate_node(whole, scope)
		if !ok do take_messages(position)
		if !ok || !is_map(value) do continue
		keys := Keys{var.text, var.text[1:], whole, text_of_type(key_of(get_field(value, IS_THERE).type))}
		node = rewritten(node, &keys, proc(keys: ^Keys, node: ^Ast_Node) -> bool {
			is_index :: proc(keys: ^Keys, node: ^Ast_Node) -> bool { return node.type == .Ident && node.id == .None && node.text == keys.index }
			switch {
			case node.type == .Var && node.text == keys.index:
				node^ = make_node(.Var, node.line, keys.key)^
				node.type_name.name = keys.type
				return true
			case (node.id == .Leq || node.id == .Less) && is_index(keys, first(node)) || node.id == .Leq && is_index(keys, last(node)):
				node^ = join_nodes(.In, make_node(.Ident, node.line, keys.key), copy_node(keys.whole))^
				return true
			case node.type == .Index && len(node.children) == 2 && is_index(keys, last(node)):
				node^ = make_node(.Ident, node.line, keys.key)^
				return true
			}
			return false
		})
	}
	return node
}
