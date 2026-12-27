package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

/*
This calculates what a pred returns for a few small values, only to guess lemmas, see discovery.odin.
*/

Sample :: struct {
	kind: enum u8 {Number, Truth, Nil, Node},
	n: int,
}

Sample_Node :: struct {
	record: ^Record,
	fields: []Sample,
}

Sampler :: struct {
	nodes: [dynamic]Sample_Node,
	by_fields: map[string]int,
	known: map[string]Sample,
	depth, steps: int,
}

Sample_Scope :: [dynamic]Named_Sample
Named_Sample :: struct {
	name: string,
	value: Sample,
}

number :: proc(n: int) -> Sample { return {.Number, n} }
truth :: proc(b: bool) -> Sample { return {.Truth, int(b)} }

make_sample :: proc(s: ^Sampler, record: ^Record, fields: []Sample) -> Sample {
	key := fmt.tprint(record.name, fields)
	if known, is_known := s.by_fields[key]; is_known do return {.Node, known}
	append(&s.nodes, Sample_Node{record, slice.clone(fields)})
	s.by_fields[strings.clone(key)] = len(s.nodes) - 1
	return {.Node, len(s.nodes) - 1}
}

sample_pred :: proc(s: ^Sampler, pred: ^Pred, args: []Sample) -> (result: Sample, ok: bool) {
	MAX_DEPTH :: 60
	MAX_STEPS :: 2_000_000
	if pred.body == nil || len(args) != len(pred.params) || s.depth > MAX_DEPTH || s.steps > MAX_STEPS do return
	key := fmt.tprint(pred.name, args)
	if known, is_known := s.known[key]; is_known do return known, true
	key = strings.clone(key)
	scope: Sample_Scope
	defer delete(scope)
	for arg, i in args do append(&scope, Named_Sample{pred.params[i], arg})
	s.depth += 1
	result, ok = sample_node(s, pred.body, &scope)
	s.depth -= 1
	if ok && pred.result.name == "Nat" && result.n < 0 do ok = false
	if ok do s.known[key] = result
	return
}

sample_node :: proc(s: ^Sampler, node: ^Ast_Node, scope: ^Sample_Scope) -> (result: Sample, ok: bool) {
	s.steps += 1
	#partial switch node.id {
	case .None:
	case .Neg:
		a := sample_node(s, first(node), scope) or_return
		return number(-a.n), true
	case .Not:
		a := sample_node(s, first(node), scope) or_return
		return truth(a.n == 0), true
	case .And, .Or, .Implies:
		a := sample_node(s, first(node), scope) or_return
		if node.id == .And && a.n == 0 do return a, true
		if node.id == .Or && a.n == 1 do return a, true
		if node.id == .Implies && a.n == 0 do return truth(true), true
		return sample_node(s, last(node), scope)
	case:
		a := sample_node(s, first(node), scope) or_return
		b := sample_node(s, last(node), scope) or_return
		#partial switch node.id {
		case .Eq:     return truth(a == b), true
		case .Neq:    return truth(a != b), true
		}
		if a.kind != .Number || b.kind != .Number do return
		#partial switch node.id {
		case .Geq:    return truth(a.n >= b.n), true
		case .Gtr:    return truth(a.n > b.n), true
		case .Leq:    return truth(a.n <= b.n), true
		case .Less:   return truth(a.n < b.n), true
		case .Plus:   return number(a.n + b.n), true
		case .Minus:  return number(a.n - b.n), true
		case .Times:  return number(a.n * b.n), true
		case .Divide: if b.n != 0 do return number(a.n / b.n), true
		case .Modulo: if b.n != 0 do return number(a.n % b.n), true
		case .Mod_Floor: if b.n != 0 do return number(a.n %% b.n), true
		}
		return
	}
	#partial switch node.type {
	case .Int:
		n, is_int := strconv.parse_int(node.text)
		return number(n), is_int
	case .Ident:
		#reverse for known in scope do if known.name == node.text do return known.value, true
		switch node.text {
		case "nil":   return {kind = .Nil}, true
		case "true":  return truth(true), true
		case "false": return truth(false), true
		}
	case .If:
		condition := sample_node(s, first(node), scope) or_return
		return sample_node(s, node.children[1] if condition.n == 1 else last(node), scope)
	case .Let:
		value := sample_node(s, first(node), scope) or_return
		append(scope, Named_Sample{node.text, value})
		result, ok = sample_node(s, last(node), scope)
		pop(scope)
		return
	case .Field:
		from := sample_node(s, first(node), scope) or_return
		if from.kind != .Node do return
		position := find_field(s.nodes[from.n].record, node.text)
		if position >= 0 do return s.nodes[from.n].fields[position], true
	case .Address: return sample_node(s, first(node), scope)
	case .Struct:
		record: ^Record
		fields: []Sample
		base := first(node)
		is_type := base.type == .Ident || base.type == .Func && len(base.meanings) == 0
		for known in scope do is_type &&= known.name != base.text
		if is_type {
			record = read_record(base.text, {type_int} if len(base.children) == 1 else nil)
			if record == nil do return
			fields = make([]Sample, len(record.fields))
			for field, i in record.fields do #partial switch field.type.kind {
			case .Pointer: fields[i] = {kind = .Nil}
			case .Bool:    fields[i] = truth(false)
			case .Int:     fields[i] = number(0)
			case:          return
			}
		} else {
			from := sample_node(s, base, scope) or_return
			if from.kind != .Node do return
			record = s.nodes[from.n].record
			fields = slice.clone(s.nodes[from.n].fields)
		}
		for set, next in node.children[1:] {
			position := next if set.text == "" && is_type else find_field(record, set.text)
			if position < 0 || position >= len(fields) do return
			fields[position] = sample_node(s, first(set), scope) or_return
		}
		return make_sample(s, record, fields), true
	case .Func:
		args: [dynamic]Sample
		defer delete(args)
		for arg in node.children do append(&args, sample_node(s, arg, scope) or_return)
		if len(node.meanings) > 1 do return
		for pred in node.meanings do return sample_pred(s, pred, args[:])
		switch node.text {
		case "min": if len(args) == 2 do return number(min(args[0].n, args[1].n)), true
		case "max": if len(args) == 2 do return number(max(args[0].n, args[1].n)), true
		case "clamp": if len(args) == 3 do return number(min(max(args[0].n, args[1].n), args[2].n)), true
		case "abs": if len(args) == 1 do return number(abs(args[0].n)), true
		case "Zahl": if len(args) == 1 do return args[0], true
		}
	}
	return
}
