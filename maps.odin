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

map_of :: proc(element: ^Type) -> ^Type {
	name := fmt.tprintf("map[int]%s", text_of_type(element))
	if record, is_known := verifier.records[name]; is_known do return type_of_record(record)
	record := new(Record)
	record.name = fmt.aprint(name)
	record.declared_name, record.is_map, record.complete = record.name, true, true
	record.fields = make([]Param, 2)
	record.fields[IS_THERE] = {"is_there", unique_type({kind = .Map, element = type_bool})}
	record.fields[BELONGS] = {"belongs", unique_type({kind = .Map, element = element})}
	verifier.records[record.name] = record
	append(&verifier.records_in_order, record)
	return type_of_record(record)
}

read_map_type :: proc(type: ^ast.Map_Type) -> ^Type {
	if verifier.reading > 0 || plain_name(type.key) != "int" do return nil
	element := read_element(type.value, type.pos) or_else nil
	return map_of(element) if element != nil && element.kind != .Unknown else nil
}

// In a package with maps in its code map[int]T is one of them in the clauses too. Without them it is a slice that has no length.
has_maps_in_code :: proc() -> bool {
	if !verifier.looked_for_maps do for theorem in verifier.procs do if theorem.lit != nil do verifier.has_maps ||= len(find_all(theorem.lit, ^ast.Map_Type)) > 0
	verifier.looked_for_maps = true
	return verifier.has_maps
}

// m[k] = x with a pointer m is a change of what is behind it.
is_pointer_to_map :: proc(lit: ^ast.Proc_Lit, name: string) -> bool {
	if lit.type.params != nil do for field in lit.type.params.list do for param in field.names do if plain_name(param) == name && field.type != nil {
		pointer := field.type.derived_expr.(^ast.Pointer_Type) or_else nil
		if pointer != nil do if _, is_whole := pointer.elem.derived_expr.(^ast.Map_Type); is_whole do return true
	}
	return false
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

// The map in m[k], also if m is a pointer to it, or nothing if this is something else.
map_in_code :: proc(expression: ^ast.Expr, state: ^State) -> (whole: Value, is_one: bool, ok: bool) {
	name := plain_name(expression)
	if behind, is_behind := strip_parens(expression).derived_expr.(^ast.Deref_Expr); is_behind do name = plain_name(behind.expr)
	if known := lookup(state.env[:], name); name == "" || known == nil || !is_map(known.value) do return {}, false, true
	whole = lookup(state.env[:], name).value
	if whole.kind != .Pointer do return whole, true, true
	has_to_hold(state, not(is_nil(whole)), expression.pos.line, fmt.tprintf("the pointer '%s' to a map is nil", name))
	return behind(whole), true, true
}

key_in_code :: proc(expression: ^ast.Expr, state: ^State) -> (key: Term, ok: bool) {
	number := evaluate_kind(expression, state, .Int) or_return
	return number.ast, true
}

make_map :: proc(lit: ^ast.Comp_Lit, type: ^Type, state: ^State) -> (whole: Value, ok: bool) {
	whole = zero(type)
	for elem in lit.elems {
		pair := elem.derived_expr.(^ast.Field_Value) or_else nil
		if pair == nil do return {}, unsupported(elem.pos, "an element of a map without a key")
		key := key_in_code(pair.field, state) or_return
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
		log("%s%s = ", ", " if shown > 0 else "", number_in(model, key))
		print_value(model, element_of_map(whole, key), depth + 1)
		shown += 1
	}
	if is_operation(rest, z3.OP_CONST_ARRAY) && argument(rest, 0) == true_formula do log(", and every other key" if shown > 0 else "every key")
	log("}}")
}

delete_key_of :: proc(call: ^ast.Call_Expr, state: ^State) -> (ok: bool) {
	if len(call.args) != 2 do return unsupported(call.pos, "this delete_key")
	name := variable_behind(call.args[0], state)
	if name == "" || !is_map(lookup(state.env[:], name).value) do return unsupported(call.pos, "delete_key with anything but a pointer to a local map")
	key := key_in_code(call.args[1], state) or_return
	variable := lookup(state.env[:], name)
	variable.value = without_key(variable.value, key)
	return true
}

// 'forall n in m :: ...' is about all keys of a map. The parser made 'forall #n in 0..<len(m) :: ... m[#n] ...' out of it, because it can't know
// that this isn't a slice.
over_keys :: proc(node: ^Ast_Node, scope: ^Scope) -> ^Ast_Node {
	Keys :: struct {
		index, key: string,
		whole: ^Ast_Node,
	}
	node := node
	for var, i in variables_of(node) do if var.type_name.name == IN_RANGE && len(var.text) > 1 && var.text[0] == '#' && last(var).text == "len" && len(last(var).children) == 1 {
		whole := first(last(var))
		be_quiet_before := len(log_entry.text.buf)
		value, ok := evaluate_node(whole, scope)
		if !ok do take_log(be_quiet_before)
		if !ok || !is_map(value) do continue
		keys := Keys{var.text, var.text[1:], whole}
		node = rewritten(node, &keys, proc(keys: ^Keys, node: ^Ast_Node) -> bool {
			is_index :: proc(keys: ^Keys, node: ^Ast_Node) -> bool { return node.type == .Ident && node.id == .None && node.text == keys.index }
			switch {
			case node.type == .Var && node.text == keys.index:
				node^ = make_node(.Var, node.line, keys.key)^
				node.type_name.name = "int"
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
