package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"
import "core:strings"
import "core:text/scanner"
import "core:unicode"

Clause_Parser :: struct {
	s: scanner.Scanner,
	imports: []Import,
	first_line: int, // where the text of the scanner starts in the file
	lines, lines_until: int,
	tok: rune,
	text: string,
	pos, last_end: int,
	op: Node_Id,
	in_header: bool, // of a switch, or behind 'decreases': there a '{' isn't the start of a struct
}

RANGE :: rune(-100)

IN_RANGE :: "in"

advance_token :: proc(parser: ^Clause_Parser) {
	parser.last_end = scanner.position(&parser.s).offset
	parser.tok = scanner.scan(&parser.s)
	if parser.s.error_count > 0 do parser.tok = scanner.EOF
	parser.text = scanner.token_text(&parser.s) if parser.tok != scanner.EOF else ""
	parser.pos = parser.s.tok_pos
	parser.op = .None
	if parser.tok > 0 {
		for end := parser.pos + 2; end <= len(parser.s.src) && slice.contains(LONG_SYMBOLS[:], parser.s.src[parser.pos:end]); end += 1 {
			scanner.next(&parser.s)
			parser.text = parser.s.src[parser.pos:end]
		}
		if strings.has_prefix(parser.text, "..") do parser.tok = RANGE
	}
	if parser.tok == scanner.Int do if end := end_of_float(parser.s.src, parser.pos + len(parser.text)); end >= 0 {
		for scanner.position(&parser.s).offset < end do scanner.next(&parser.s)
		parser.tok, parser.text = scanner.Float, parser.s.src[parser.pos:end]
	}
	if parser.tok == scanner.Ident && scanner.peek(&parser.s) == '.' do for other in parser.imports do if other.name == parser.text {
		ahead := parser.s
		scanner.next(&ahead)
		if scanner.scan(&ahead) != scanner.Ident do break
		// What odin-prover knows of a package of Odin, as intrinsics.count_ones, is built in without the name of the package.
		parser.text = parser.s.src[parser.pos if other.owner != nil else ahead.tok_pos:ahead.tok_end]
		parser.s = ahead
		break
	}
	for operator, id in operators do if operator.text == parser.text && operator.precedence < SINGLE do parser.op = id
}

end_of_digits :: proc(src: string, start: int) -> int {
	at := start
	for at < len(src) && (src[at] >= '0' && src[at] <= '9' || src[at] == '_') do at += 1
	return at
}

// Where the rest of a number like 0.5 or 1e-3 ends, or -1. In 0..<n and in x.0.next there is none.
end_of_float :: proc(src: string, at: int) -> int {
	end := at
	if at < len(src) && src[at] == '.' do if after := end_of_digits(src, at + 1); after > at + 1 do end = after
	if end < len(src) && (src[end] == 'e' || src[end] == 'E') {
		from := end + 1
		if from < len(src) && (src[from] == '-' || src[from] == '+') do from += 1
		if after := end_of_digits(src, from); after > from do end = after
	}
	return end if end > at else -1
}

@(rodata)
LONG_SYMBOLS := [?]string{"%%", "&&", "&~", "||", "==", "==>", "!=", ">=", ">>", "<=", "<<", "::", ":=", "->", "..", "..<", "..=", "<==", "<==>", "=>", "<>", "/\\", "\\/"}

// Written in other provers, and what it is here
@(rodata)
FOREIGN := [?][2]string{{"<==>", "=="}, {"=>", "==>"}, {"<>", "!="}, {"/\\", "&&"}, {"\\/", "||"}}

new_node :: proc(parser: ^Clause_Parser, type: Node_Type) -> (node: ^Ast_Node) {
	node = new(Ast_Node)
	node.type = type
	node.id = parser.op if type == .Rel || type == .Func else .None
	node.text = parser.text
	node.pos = parser.pos
	node.line = current_line(parser)
	return
}

next_text :: proc(parser: Clause_Parser) -> string {
	ahead := parser
	advance_token(&ahead)
	return ahead.text
}

current_line :: proc(parser: ^Clause_Parser) -> int {
	position := parser.pos if parser.tok != scanner.EOF else len(parser.s.src)
	parser.lines += strings.count(parser.s.src[parser.lines_until:max(position, parser.lines_until)], "\n")
	parser.lines_until = max(position, parser.lines_until)
	return parser.first_line + parser.lines
}

@(rodata) CLAUSE_WORDS := [?]string{"requires", "ensures", "invariant", "decreases", "assert", "use", "label", "ghost", "where", "trusted"}

syntax_error :: proc(parser: ^Clause_Parser, expected: string) -> (ok: bool) {
	if verifier != nil && verifier.is_quiet do return false
	log("%s: expected %s, got ", place(current_line(parser)), expected)
	for symbol in FOREIGN do if parser.text == symbol[0] {
		log_line("'%s', which is written '%s' here", symbol[0], symbol[1])
		return false
	}
	if parser.tok == scanner.EOF do log_line("end of clause" if parser.s.error_count == 0 else "a string, rune or number that isn't complete")
	else do log("'%s'%s\n", parser.text, did_you_mean(parser.text, CLAUSE_WORDS[:]) if strings.has_prefix(expected, "requires") else "")
	return false
}

// Operators of the same precedence are left associative, except for a ==> (b ==> c). x if cond else y binds the loosest, at 0.
parse_expression :: proc(parser: ^Clause_Parser, min_prec: int = 0) -> (left: ^Ast_Node, ok: bool) {
	left = parse_operand(parser) or_return
	for parser.op != .None && precedence(parser.op) >= min_prec {
		if parser.op == .In && is_range_ahead(parser^) {
			advance_token(parser)
			low := parse_expression(parser, precedence(.Plus)) or_return
			op: Node_Id = .Leq if parser.text == "..=" else .Less
			advance_token(parser)
			high := parse_expression(parser, precedence(.Plus)) or_return
			left = join_nodes(.And, join_nodes(.Leq, low, left), join_nodes(op, left, high))
			left.traversal_flags += {.Range}
			continue
		}
		node := new_node(parser, .Func if precedence(parser.op) >= precedence(.Plus) else .Rel)
		advance_token(parser)
		right := parse_expression(parser, precedence(node.id) + (0 if node.id == .Implies else 1)) or_return
		append(&node.children, left, right)
		left = node
	}
	if min_prec == 0 && parser.tok == scanner.Ident && parser.text == "if" {
		node := new_node(parser, .If)
		advance_token(parser)
		condition := parse_expression(parser, 1) or_return
		expect_token(parser, "else") or_return
		append(&node.children, condition, left, parse_expression(parser) or_return)
		left = node
	}
	return left, true
}

is_range_ahead :: proc(parser: Clause_Parser) -> bool {
	parser := parser
	depth := 0
	for {
		advance_token(&parser)
		switch parser.tok {
		case scanner.EOF, '{', '}', ',': return false
		case '(', '[': depth += 1
		case ')', ']':
			depth -= 1
			if depth < 0 do return false
		case RANGE: if depth == 0 do return parser.text != ".."
		}
		if depth == 0 && parser.op != .None && precedence(parser.op) < precedence(.Plus) do return false
	}
}

parse_operand :: proc(parser: ^Clause_Parser) -> (node: ^Ast_Node, ok: bool) {
	if prefix := parser.text; slice.contains([]string{"-", "!", "~", "&", "transmute"}, prefix) {
		node = new_node(parser, .Address if prefix == "&" else .Convert if prefix == "transmute" else .Func)
		node.id = .Neg if prefix == "-" else .Not if prefix == "!" else .Bit_Not if prefix == "~" else .None
		advance_token(parser)
		if node.type == .Convert {
			expect_token(parser, "(") or_return
			node.type_name = parse_type_name(parser) or_return
			expect_token(parser, ")") or_return
		}
		append(&node.children, parse_operand(parser) or_return)
		return node, true
	}
	node = parse_primary(parser) or_return
	for {
		parent: ^Ast_Node
		switch parser.tok {
		case '{':
			if parser.in_header do return node, true
			parent = new_node(parser, .Struct)
			advance_token(parser)
			append(&parent.children, node)
			for parser.tok != '}' {
				set := new_node(parser, .Set)
				if parser.tok == scanner.Ident && next_text(parser^) == "=" {
					advance_token(parser)
					advance_token(parser)
				} else do set.text = ""
				append(&set.children, parse_expression(parser) or_return)
				append(&parent.children, set)
				accept_token(parser, ",") or_break
			}
			expect_token(parser, "}") or_return
		case '[':
			parent = new_node(parser, .Index)
			advance_token(parser)
			append(&parent.children, node)
			append(&parent.children, parse_expression(parser) or_return if parser.text != ":" else new_node(parser, .None))
			if parser.text == ":" {
				parent.type = .Part
				advance_token(parser)
				append(&parent.children, parse_expression(parser) or_return if parser.tok != ']' else new_node(parser, .None))
			} else if parser.text == ":=" {
				parent.type = .Update
				advance_token(parser)
				append(&parent.children, parse_expression(parser) or_return)
			}
			expect_token(parser, "]") or_return
		case '^':
			parent = new_node(parser, .Behind)
			advance_token(parser)
			append(&parent.children, node)
		case '.':
			advance_token(parser)
			if parser.tok == '(' {
				parent = new_node(parser, .Variant)
				advance_token(parser)
				parent.type_name = parse_type_name(parser) or_return
				expect_token(parser, ")") or_return
				append(&parent.children, node)
				break
			}
			parent = new_node(parser, .Field)
			expect_identifier(parser, "the name of a field") or_return
			append(&parent.children, node)
		case: return node, true
		}
		node = parent
	}
}

// 123 | "text" | name | .name | name(expr, ...) | (expr) | forall ... | exists ...
parse_primary :: proc(parser: ^Clause_Parser) -> (node: ^Ast_Node, ok: bool) {
	if parser.text == "let" do return {}, syntax_error(parser, "an expression. There is no 'let x = e in f' here: give the value a name with 'x := e' on its own line at the beginning of the pred, and use 'x' after that")
	switch parser.tok {
	case '(':
		advance_token(parser)
		node = parse_expression(parser) or_return
	case '{':
		node = new_node(parser, .Literal)
		advance_token(parser)
		for parser.text != "}" {
			rest := new_node(parser, .Rest)
			is_rest := accept_token(parser, "..")
			append(&node.children, parse_expression(parser) or_return)
			if is_rest {
				append(&rest.children, last(node))
				node.children[len(node.children)-1] = rest
			}
			accept_token(parser, ",") or_break
		}
		return node, expect_token(parser, "}")
	case '.':
		advance_token(parser)
		node = new_node(parser, .Member)
		expect_identifier(parser, "the name of an enum value") or_return
		return node, true
	case scanner.Int, scanner.Float:
		node = new_node(parser, .Int if parser.tok == scanner.Int else .Float)
		advance_token(parser)
		return node, true
	case scanner.String, scanner.Char:
		node = new_node(parser, .String if parser.tok == scanner.String else .Rune)
		advance_token(parser)
		return node, true
	case scanner.Ident:
		if parser.text == "forall" || parser.text == "exists" do return parse_forall(parser)
		if parser.text == "switch" do return parse_switch(parser)
		node = new_node(parser, .Ident)
		line := current_line(parser)
		advance_token(parser)
		if parser.tok != '(' || current_line(parser) != line do return node, true
		node.type = .Func
		advance_token(parser)
		for parser.tok != ')' {
			append(&node.children, parse_expression(parser) or_return)
			accept_token(parser, ",") or_break
		}
	case:
		syntax_error(parser, "an expression")
		return nil, false
	}
	expect_token(parser, ")") or_return
	return node, true
}

// switch expr { case expr, ...: expr case: expr }
parse_switch :: proc(parser: ^Clause_Parser) -> (node: ^Ast_Node, ok: bool) {
	node = new_node(parser, .Switch)
	advance_token(parser)
	outer := parser.in_header
	parser.in_header = true
	append(&node.children, parse_expression(parser) or_return)
	parser.in_header = false
	defer parser.in_header = outer
	expect_token(parser, "{") or_return
	for parser.text != "}" {
		part := new_node(parser, .Case)
		expect_token(parser, "case") or_return
		for parser.text != ":" {
			if first(node).id == .In {
				label := new_node(parser, .Var)
				label.type_name = parse_type_name(parser) or_return
				append(&part.children, label)
			} else do append(&part.children, parse_expression(parser) or_return)
			accept_token(parser, ",") or_break
		}
		expect_token(parser, ":") or_return
		append(&part.children, parse_expression(parser) or_return)
		append(&node.children, part)
	}
	advance_token(parser)
	return node, true
}

parse_lets :: proc(parser: ^Clause_Parser, params: []string, lets: ^[dynamic]^Ast_Node) -> (ok: bool) {
	for parser.tok == scanner.Ident {
		if next_text(parser^) != ":=" do break
		let := new_node(parser, .Let)
		if slice.contains(params, parser.text) {
			log("%s: '%s' is a parameter already\n", place(current_line(parser)), parser.text)
			return false
		}
		advance_token(parser)
		advance_token(parser)
		append(&let.children, parse_expression(parser) or_return)
		append(lets, let)
	}
	return true
}

replace_lets :: proc(node: ^Ast_Node, lets: []^Ast_Node) -> ^Ast_Node {
	node := node
	#reverse for let in lets do node = rewritten(node, let, proc(let, node: ^Ast_Node) -> bool {
		if node.type != .Ident || node.text != let.text do return false
		node^ = let.children[0]^
		return true
	})
	return node
}

// forall i, j: int, x: ^T :: expr | forall i in a..<b, j in a..=i :: expr, where i in a..<b becomes a <= i && i < b ==> expr. The same for
// exists, with && expr.
parse_forall :: proc(parser: ^Clause_Parser) -> (node: ^Ast_Node, ok: bool) {
	node = new_node(parser, .Forall if parser.text == "forall" else .Exists)
	advance_token(parser)
	ranges: ^Ast_Node
	elements: [dynamic]^Ast_Node
	for {
		first := len(node.children)
		for {
			var := new_node(parser, .Var)
			expect_identifier(parser, "a variable name") or_return
			append(&node.children, var)
			accept_token(parser, ",") or_break
		}
		if parser.tok == scanner.Ident && parser.text == "in" {
			advance_token(parser)
			low := parse_expression(parser, precedence(.Plus)) or_return
			op := parser^
			high: ^Ast_Node
			if parser.text == "::" || parser.text == "," { // 'x in a' or 'x, i in a': x is a[i]
				if len(node.children) > first + 2 do return {}, syntax_error(parser, "one name for the element and one for the index")
				element := node.children[first]
				if len(node.children) == first + 1 do node.children[first] = make_node(.Var, element.line, fmt.aprintf("#%s", element.text))
				else do ordered_remove(&node.children, first)
				index := make_node(.Ident, element.line, last(node).text)
				append(&elements, make_node(.Let, element.line, element.text, make_node(.Index, element.line, "[", low, index)))
				op.text, high, low = "..<", make_node(.Func, element.line, "len", low), make_node(.Int, element.line, "0")
			} else {
				if parser.tok != RANGE || parser.text == ".." do return {}, syntax_error(parser, "'..<' or '..=' for numbers, or '::' if this is all of a slice")
				advance_token(parser)
				high = parse_expression(parser, precedence(.Plus)) or_return
			}
			for var in node.children[first:] {
				var.type_name.name = IN_RANGE
				if op.text != "..<" do var.traversal_flags += {.Inclusive}
				append(&var.children, copy_node(low), copy_node(high))
				x := make_node(.Ident, var.line, var.text)
				x.pos = var.pos
				ranges = join_nodes(.And, ranges, join_nodes(.Leq, copy_node(low), x))
				ranges = join_nodes(.And, ranges, join_nodes(.Less if op.text == "..<" else .Leq, x, copy_node(high)))
			}
		} else if parser.text != "::" {
			if parser.text != ":" do return {}, syntax_error(parser, "':' and a type, or 'in' and a range")
			advance_token(parser)
			type := parser^
			name := parse_type_name(parser) or_return
			for var in node.children[first:] {
				var.type_name = name
				append(&var.children, new_node(&type, .Ident))
			}
		}
		accept_token(parser, ",") or_break
	}
	expect_token(parser, "::") or_return
	body := parse_expression(parser) or_return
	if ranges != nil {
		if node.type == .Exists do body = join_nodes(.And, ranges, body)
		else if body.id == .Implies {
			condition, then := first(body), last(body)
			body = join_nodes(.Implies, join_nodes(.And, ranges, condition), then)
		} else do body = join_nodes(.Implies, ranges, body)
	}
	append(&node.children, body)
	return replace_lets(node, elements[:]) if len(elements) > 0 else node, true
}

join_nodes :: proc(op: Node_Id, a, b: ^Ast_Node) -> (node: ^Ast_Node) {
	if a == nil do return b
	node = new(Ast_Node)
	node.type, node.id = .Rel, op
	node.pos, node.line = b.pos, b.line
	node.text = operators[op].text
	append(&node.children, a, b)
	return
}

accept_token :: proc(parser: ^Clause_Parser, text: string) -> (is_there: bool) {
	if parser.text != text do return false
	advance_token(parser)
	return true
}

expect_token :: proc(parser: ^Clause_Parser, text: string) -> (ok: bool) {
	return accept_token(parser, text) || syntax_error(parser, fmt.tprintf("'%s'", text))
}

expect_identifier :: proc(parser: ^Clause_Parser, what: string) -> (ok: bool) {
	if parser.tok != scanner.Ident do return syntax_error(parser, what)
	advance_token(parser)
	return true
}


// What to call a pred that would hide one of the builtins: 'at' and 'old' are the two that can't be used.
rename_of_builtin :: proc(name: string) -> string {
	return "element_at" if name == "at" else "value_before"
}

// name :: pred(name: type, ...) -> type { decreases expr return expr }, and @(opaque) can be before the name. Axioms and lemmas have clauses in
// the braces, and a lone expression is an ensures. 'name := expr' gives something a name for the rest.
parse_pred :: proc(parser: ^Clause_Parser, keyword := "pred") -> (pred: ^Pred, ok: bool) {
	pred = new(Pred)
	if parser.tok == '@' {
		advance_token(parser)
		expect_token(parser, "(") or_return
		expect_token(parser, "opaque") or_return
		expect_token(parser, ")") or_return
		pred.is_opaque = true
	}
	pred.name = parser.text
	pred.place = new_node(parser, .Ident)
	expect_identifier(parser, "a name") or_return
	expect_token(parser, "::") or_return
	expect_token(parser, keyword) or_return
	if pred.name == "at" || pred.name == "old" {
		// Naming the way out matters: 'at' and 'old' are read as the builtins everywhere a clause can use them, so a
		// pred with that name is never called, and the only symptom is a message about a label or an old value.
		log("%s: a %s can't be called '%s', because that is something built in; give it another name, such as '%s',\n",
			place(current_line(parser)), keyword, pred.name, rename_of_builtin(pred.name))
		return pred, false
	}
	expect_token(parser, "(") or_return
	if parser.text != ")" {
		for {
			append(&pred.params, parser.text)
			append(&pred.types, Type_Name{})
			expect_identifier(parser, "a parameter name") or_return
			if parser.tok == ':' {
				advance_token(parser)
				type := parse_type_name(parser) or_return
				#reverse for &other in pred.types {
					if other.name != "" do break
					other = type
					pred.is_polymorphic ||= is_polymorphic(type)
				}
			}
			accept_token(parser, ",") or_break
		}
	}
	expect_token(parser, ")") or_return
	pred.result = {name = "bool"}
	if accept_token(parser, "->") do pred.result = parse_type_name(parser) or_return
	if keyword == "pred" && (parser.tok == scanner.EOF || starts_item(parser^)) do return pred, true
	if _, is_clause := clause_type(parser); is_clause do return {}, syntax_error(parser, "'{', because the clauses of a lemma are inside of its braces")
	expect_token(parser, "{") or_return
	if keyword == "pred" {
		if type, is_clause := clause_type(parser); is_clause && type == .Decreases do pred.decreases = parse_decreases(parser) or_return
		lets: [dynamic]^Ast_Node
		parse_lets(parser, pred.params[:], &lets) or_return
		accept_token(parser, "return") // as in Odin, or without it
		pred.body = parse_expression(parser) or_return
		#reverse for let in lets {
			append(&let.children, pred.body)
			pred.body = let
		}
		expect_token(parser, "}") or_return
		pred.recursive = calls(pred.body, pred.name)
		return pred, true
	}
	requires, ensures: ^Ast_Node
	lets: [dynamic]^Ast_Node
	for parser.text != "}" {
		parse_lets(parser, pred.params[:], &lets) or_return
		if parser.text == "}" do break
		start := parser.pos
		type, is_clause := clause_type(parser)
		switch {
		case is_clause && type == .Decreases && keyword == "lemma" && pred.decreases == nil:
			pred.decreases = replace_lets(parse_decreases(parser) or_return, lets[:])
		case is_clause && (type == .Requires || type == .Ensures):
			advance_token(parser)
			prop := replace_lets(parse_expression(parser) or_return, lets[:])
			if type == .Requires do requires = join_nodes(.And, requires, prop)
			else do ensures = join_nodes(.And, ensures, prop)
		case is_clause && keyword == "lemma" && (type == .Use || type == .Assert):
			advance_token(parser)
			clause := Clause{type = type, line = parser.first_line + strings.count(parser.s.src[:start], "\n"), prop = replace_lets(parse_expression(parser) or_return, lets[:])}
			clause.text = strings.trim_space(parser.s.src[start:len(parser.s.src) if parser.tok == scanner.EOF else parser.pos])
			append(&pred.hints, clause)
		case !is_clause && ensures == nil: ensures = replace_lets(parse_expression(parser) or_return, lets[:])
		case:
			return {}, syntax_error(parser, "requires, ensures, decreases, use, assert or '}'" if keyword == "lemma" else "requires, ensures or '}'")
		}
	}
	if ensures == nil do return {}, syntax_error(parser, fmt.tprintf("an ensures in the %s '%s'", keyword, pred.name))
	expect_token(parser, "}") or_return
	pred.body = join_nodes(.Implies, requires, ensures)
	pred.recursive = calls(pred.body, pred.name)
	return pred, true
}

// name :: expression | name: type : expression
parse_constant :: proc(parser: ^Clause_Parser) -> (pred: ^Pred, ok: bool) {
	pred = new(Pred)
	pred.name, pred.place, pred.is_constant = parser.text, new_node(parser, .Ident), true
	advance_token(parser)
	if accept_token(parser, ":") {
		pred.result = parse_type_name(parser) or_return
		expect_token(parser, ":") or_return
	} else do expect_token(parser, "::") or_return
	pred.body = parse_expression(parser) or_return
	if pred.result.name == "" do #partial switch base := first(pred.body); pred.body.type {
	case .Int: pred.result.name = "int"
	case .Struct: if base.type == .Ident do pred.result.name = base.text
	}
	return pred, true
}

parse_decreases :: proc(parser: ^Clause_Parser) -> (list: ^Ast_Node, ok: bool) {
	list = new_node(parser, .List)
	advance_token(parser)
	outer := parser.in_header
	parser.in_header = true
	defer parser.in_header = outer
	for {
		append(&list.children, parse_expression(parser) or_return)
		if !accept_token(parser, ",") do return list, true
	}
}

// name :: struct { ... } and enums and unions. The code doesn't know about them, and the fields can be maps too.
parse_odin_type :: proc(parser: ^Clause_Parser) -> (declaration: Type_Decl, ok: bool) {
	declaration.name = parser.text
	declaration.place = new_node(parser, .Ident)
	start := parser.pos
	for parser.tok != '{' && parser.tok != scanner.EOF do advance_token(parser)
	for depth := 0; parser.tok != scanner.EOF; {
		depth += 1 if parser.tok == '{' else -1 if parser.tok == '}' else 0
		advance_token(parser)
		if depth == 0 do break
	}
	declaration.text = parser.s.src[start:parser.last_end]
	BEFORE :: "package p\n"
	tree := parse_odin("a clause", fmt.aprintf("%s%s\n", BEFORE, declaration.text))
	if tree == nil || len(tree.decls) != 1 do return {}, syntax_error(parser, "a type as in Odin above this")
	declaration.in_odin = tree.decls[0]
	for node in nodes_in(declaration.in_odin) do if type, is_struct := node.derived.(^ast.Struct_Type); is_struct do for field in type.fields.list do for name in field.names {
		from, to := field.type.pos.offset - len(BEFORE), field.type.end.offset - len(BEFORE)
		append(&declaration.fields, Written_Field{plain_name(name), declaration.text[from:to], from, to})
	}
	for node in nodes_in(declaration.in_odin) {
		node.pos.line += declaration.place.line - 2
		node.pos.file, node.pos.offset, node.end.offset = IN_CLAUSE, 0, 0
	}
	make_lists_in_code(declaration.in_odin)
	return declaration, true
}

IN_CLAUSE :: "a clause" // the file of a declaration that isn't in the code

parse_type_definition :: proc(parser: ^Clause_Parser) -> (declaration: Type_Decl, ok: bool) {
	declaration.name = parser.text
	declaration.place = new_node(parser, .Ident)
	expect_identifier(parser, "a name") or_return
	expect_token(parser, "::") or_return
	if parser.text == "type" {
		advance_token(parser)
		return declaration, true
	}
	declaration.is_alias = true
	declaration.alias = parse_type_name(parser) or_return
	return declaration, true
}

// After the word ghost: name: type | name := value | name = value | name += value, and also -= and *=
parse_ghost :: proc(parser: ^Clause_Parser, clause: ^Clause) -> (value: ^Ast_Node, variable: Ghost_Variable, ok: bool) {
	name := new_node(parser, .Ident)
	clause.target = parser.text
	expect_identifier(parser, "the name of a ghost variable") or_return
	op := parser.op
	switch {
	case parser.text == ":":
		advance_token(parser)
		variable = {name = clause.target, place = name}
		variable.type = parse_type_name(parser) or_return
		return nil, variable, true
	case parser.text == ":=": clause.is_new = true
	case parser.tok == '=' && op == .None:
	case op == .Plus || op == .Minus || op == .Times:
		advance_token(parser)
		if parser.tok != '=' || parser.op != .None do return {}, {}, syntax_error(parser, "'='")
	case: return {}, {}, syntax_error(parser, "':' and a type, or ':=', '=' or '+=' and a value")
	}
	advance_token(parser)
	value = parse_expression(parser) or_return
	if !clause.is_new && op != .None do value = join_nodes(op, name, value)
	return value, variable, true
}

names_of_ghosts :: proc(parser: ^Clause_Parser) -> (names: []string, is_list: bool) {
	ahead := parser^
	found: [dynamic]string
	for ahead.tok == scanner.Ident {
		append(&found, ahead.text)
		advance_token(&ahead)
		if ahead.text != "," do break
		advance_token(&ahead)
	}
	if len(found) < 2 || ahead.text != ":=" do return
	advance_token(&ahead)
	parser^ = ahead
	return found[:], true
}

// name | ^type | []type | [number]type | map[int]type | proc(name: type, ...) -> type, and the name can be $T or name(type, ...)
parse_type_name :: proc(parser: ^Clause_Parser) -> (type: Type_Name, ok: bool) {
	switch parser.tok {
	case '[':
		advance_token(parser)
		type.is_slice = parser.tok == ']'
		if !type.is_slice do type.length = parse_expression(parser) or_return
		expect_token(parser, "]") or_return
	case scanner.Ident:
		if parser.text == "proc" do return parse_procedure_type(parser)
		if parser.text != "map" do break
		type.is_map = true
		advance_token(parser)
		expect_token(parser, "[") or_return
		expect_token(parser, "int") or_return
		expect_token(parser, "]") or_return
	}
	type.is_pointer = accept_token(parser, "^")
	if parser.tok == '[' || parser.text == "map" || parser.text == "^" {
		type.inside = new_clone(parse_type_name(parser) or_return)
		type.name = text_of_type_name(type.inside^)
		return type, true
	}
	type.is_polymorphic = accept_token(parser, "$")
	type.name = parser.text
	line := current_line(parser)
	expect_identifier(parser, "a type") or_return
	if parser.tok != '(' || current_line(parser) != line do return type, true
	advance_token(parser)
	arguments: [dynamic]Type_Name
	for {
		append(&arguments, parse_type_name(parser) or_return)
		accept_token(parser, ",") or_break
	}
	type.arguments = arguments[:]
	return type, expect_token(parser, ")")
}

parse_procedure_type :: proc(parser: ^Clause_Parser) -> (type: Type_Name, ok: bool) {
	advance_token(parser)
	expect_token(parser, "(") or_return
	arguments: [dynamic]Type_Name
	first := 0
	for parser.tok != ')' {
		expect_identifier(parser, "a parameter name") or_return
		append(&arguments, Type_Name{})
		if accept_token(parser, ":") {
			parameter := parse_type_name(parser) or_return
			for &argument in arguments[first:] do argument = parameter
			first = len(arguments)
		}
		accept_token(parser, ",") or_break
	}
	expect_token(parser, ")") or_return
	expect_token(parser, "->") or_return
	append(&arguments, parse_type_name(parser) or_return)
	return {name = "proc", is_procedure = true, arguments = arguments[:]}, true
}

is_polymorphic :: proc(type: Type_Name) -> bool {
	for argument in type.arguments do if is_polymorphic(argument) do return true
	return type.is_polymorphic || type.inside != nil && is_polymorphic(type.inside^)
}

calls :: proc(node: ^Ast_Node, name: string) -> bool {
	if is_call(node) && node.text == name do return true
	for child in node.children do if calls(child, name) do return true
	return false
}

starts_item :: proc(parser: Clause_Parser) -> bool {
	parser := parser
	if _, is_clause := clause_type(&parser); is_clause do return true
	return definition_type(parser) != ""
}

definition_type :: proc(parser: Clause_Parser) -> string {
	parser := parser
	if parser.tok == '@' {
		for parser.tok != ')' && parser.tok != scanner.EOF do advance_token(&parser)
		advance_token(&parser)
	}
	if parser.tok != scanner.Ident do return ""
	if parser.text == "import" do return "import"
	advance_token(&parser)
	if parser.text == ":" {
		advance_token(&parser)
		if _, ok := parse_type_name(&parser); !ok || parser.text != ":" do return ""
		return "constant"
	}
	if parser.text != "::" do return ""
	advance_token(&parser)
	switch parser.text {
	case "pred", "type", "axiom", "lemma": return parser.text
	case "map", "^", "[": return "type"
	case "struct", "enum", "union": return "Odin"
	}
	return "constant"
}

clause_type :: proc(parser: ^Clause_Parser) -> (type: Clause_Type, ok: bool) {
	@(static, rodata) words := [Clause_Type]string{
		.Requires = "requires", .Ensures = "ensures", .Invariant = "invariant", .Assert = "assert", .Label = "label",
		.Use = "use", .Decreases = "decreases", .Trusted = "trusted", .Ghost = "ghost", .Where = "where",
	}
	if parser.tok == scanner.Ident do for word, type in words do if word == parser.text do return type, true
	return
}

parse_spec :: proc(comments: ^ast.Comment_Group) -> (spec: Spec) {
	for comment in comments.list {
		src := strings.trim_space(comment.text)
		src = src[2:len(src)-2] if strings.has_prefix(src, "/*") else src[2:]
		src = strings.trim_left_space(src)
		if !strings.has_prefix(src, "@Verif") || len(src) > len("@Verif") && is_part_of_name(src[len("@Verif")]) do continue
		src = src[len("@Verif"):]
		skipped := comment.text[:strings.index(comment.text, "@Verif")]
		parse_clauses(&spec, src, comment.pos.line + strings.count(skipped, "\n"))
	}
	return
}

is_part_of_name :: proc(b: byte) -> bool { return b == '_' || b >= 'a' && b <= 'z' || b >= 'A' && b <= 'Z' || b >= '0' && b <= '9' || b >= 0x80 }

make_parser :: proc(src: string, line: int) -> (parser: Clause_Parser) {
	parser.first_line = line
	scanner.init(&parser.s, src, "")
	parser.s.error = proc(s: ^scanner.Scanner, message: string) {}
	parser.s.flags -= {.Scan_Floats} // or it takes the 0. from 0..<n
	if source := source_of(line); source != nil do parser.imports = source.imports
	return
}

// A clause that odin-prover makes itself, or nil if it can't be one. Its names can start with a '#', which nobody else can write.
clause_from :: proc(state: ^State, line: int, text: string) -> ^Ast_Node {
	be_quiet()
	parser := make_parser(strings.clone(text), line)
	parser.s.is_ident_rune = proc(ch: rune, i: int) -> bool {
		return ch == '_' || ch == '#' || unicode.is_letter(ch) || i > 0 && unicode.is_digit(ch)
	}
	advance_token(&parser)
	node, ok := parse_expression(&parser)
	if !ok || parser.tok != scanner.EOF do return nil
	locals: Local_Names
	for binding in state.env do locals[binding.name] = binding.value.kind == .Procedure
	rename_node(node, source_of(line), &locals)
	return node
}

code_of :: proc(node: ^ast.Node) -> string {
	from, to, own := node.pos.offset, node.end.offset, len(verifier.file.src)
	return verifier.file.src[from:min(to, own)] if from < own else made_code[from - own:to - own]
}

parse_clauses :: proc(spec: ^Spec, src: string, line: int) {
	if options.log_clauses do log_line("%v", strings.trim_space(src))
	ep := make_parser(src, line)
	advance_token(&ep)
	if ep.tok != scanner.EOF && !starts_item(ep) {
		spec.broken = true
		syntax_error(&ep, "requires, ensures, invariant, decreases, assert, use, label, trusted, a pred, a type, an axiom or a lemma")
	}
	for ep.tok != scanner.EOF {
		if !starts_item(ep) {
			advance_token(&ep)
			continue
		}
		kind := definition_type(ep)
		if kind == "constant" && spec.broken { // or it is only the end of something else
			advance_token(&ep)
			continue
		}
		if !(parse_clause(&ep, spec) if kind == "" else parse_definition(&ep, spec, kind)) do spec.broken = true
	}
}

parsed_text :: proc(parser: ^Clause_Parser, start: int) -> (text: string, ok: bool) {
	if parser.tok != scanner.EOF && !starts_item(parser^) do return "", syntax_error(parser, "an operator or end of clause")
	return strings.trim_space(parser.s.src[start:parser.last_end]), true
}

parse_definition :: proc(parser: ^Clause_Parser, spec: ^Spec, kind: string) -> (ok: bool) {
	start := parser.pos
	switch kind {
	case "import":
		advance_token(parser)
		if parser.tok == scanner.Ident do advance_token(parser)
		if parser.tok != scanner.String do return syntax_error(parser, "the path of a package")
		advance_token(parser)
		parsed_text(parser, start) or_return
	case "Odin":
		type := parse_odin_type(parser) or_return
		type.text = parsed_text(parser, start) or_return
		append(&spec.types, type)
	case "type":
		type := parse_type_definition(parser) or_return
		type.text = parsed_text(parser, start) or_return
		append(&spec.types, type)
	case "constant":
		pred := parse_constant(parser) or_return
		pred.text = parsed_text(parser, start) or_return
		append(&spec.preds, pred)
	case:
		pred := parse_pred(parser, kind) or_return
		if kind != "pred" && pred.recursive do return syntax_error(parser, fmt.tprintf("what the %s says, without using itself", kind))
		pred.is_opaque &&= pred.body != nil
		pred.text = parsed_text(parser, start) or_return
		if options.log_trees && pred.body != nil do print_ast(pred.body)
		append(&spec.preds if kind == "pred" else &spec.axioms if kind == "axiom" else &spec.lemmas, pred)
	}
	return true
}

parse_clause :: proc(parser: ^Clause_Parser, spec: ^Spec) -> (ok: bool) {
	start := parser.pos
	clause := Clause{line = current_line(parser), source = parser.s.src}
	clause.type, _ = clause_type(parser)
	if clause.type != .Decreases do advance_token(parser)
	#partial switch clause.type {
	case .Trusted:
	case .Decreases: clause.prop = parse_decreases(parser) or_return
	case .Where:
		from := parser.pos
		for parser.tok != scanner.EOF && !starts_item(parser^) do advance_token(parser)
		text := strings.trim_space(parser.s.src[from:parser.last_end])
		tree := parse_odin("where", fmt.aprintf("package p\nx :: where_clauses(%s)\n", text))
		if tree == nil do return false
		clause.conditions = tree.decls[0].derived_stmt.(^ast.Value_Decl).values[0].derived_expr.(^ast.Call_Expr).args
	case .Label:
		clause.target = parser.text
		expect_identifier(parser, "a name") or_return
	case .Ghost:
		variable: Ghost_Variable
		if names, is_list := names_of_ghosts(parser); is_list { // a, b := x, y
			for name, i in names {
				if i > 0 do expect_token(parser, ",") or_return
				one, from := clause, parser.pos
				one.target, one.is_new = name, true
				one.prop = parse_expression(parser) or_return
				one.text = fmt.aprintf("ghost %s := %s", name, strings.trim_space(parser.s.src[from:parser.last_end]))
				append(&spec.clauses, one)
			}
			return true
		}
		clause.prop, variable = parse_ghost(parser, &clause) or_return
		if clause.prop == nil {
			variable.text = parsed_text(parser, start) or_return
			append(&spec.ghosts, variable)
			return true
		}
	case: clause.prop = parse_expression(parser) or_return
	}
	clause.text = parsed_text(parser, start) or_return
	if options.log_trees && clause.prop != nil do print_ast(clause.prop)
	#partial switch clause.type {
	case .Requires, .Ensures, .Invariant: append_parts(spec, clause, clause.text)
	case: append(&spec.clauses, clause)
	}
	return true
}

// 'ensures a && b' is the same as 'ensures a ensures b', and if one of them is wrong then only that is printed.
append_parts :: proc(spec: ^Spec, clause: Clause, text: string) {
	if clause.prop.id != .And || .Range in clause.prop.traversal_flags || words_of_node(first(clause.prop), text) == "" || words_of_node(last(clause.prop), text) == "" {
		append(&spec.clauses, clause)
		return
	}
	for part in ([2]^Ast_Node{first(clause.prop), last(clause.prop)}) {
		one := clause
		one.prop = part
		one.line = part.line
		one.text = fmt.aprintf("%s %s", text[:strings.index_any(text, " \t\r\n(")], words_of_node(part, text))
		append_parts(spec, one, text)
	}
}

words_of_node :: proc(node: ^Ast_Node, text: string) -> string {
	from, to := len(text), 0
	for part in nodes_in(node) {
		start := int(uintptr(raw_data(part.text))) - int(uintptr(raw_data(text)))
		if len(part.text) == 0 || start < 0 || start + len(part.text) > len(text) do continue
		from, to = min(from, start), max(to, start + len(part.text))
	}
	if from >= to do return ""
	open, missing := 0, 0
	for c in text[from:to] do switch c {
	case '(', '[', '{': open += 1
	case ')', ']', '}':
		if open == 0 do missing += 1
		else do open -= 1
	}
	for ; missing > 0 && from > 0; from -= 1 do if text[from-1] == '(' || text[from-1] == '[' do missing -= 1
	for ; open > 0 && to < len(text); to += 1 do if text[to] == ')' || text[to] == ']' || text[to] == '}' do open -= 1
	return text[from:to]
}

has_verif :: proc(comments: ^ast.Comment_Group) -> bool { for comment in comments.list do if strings.contains(comment.text, "@Verif") do return true; return false }

comments_above :: proc(file: ^ast.File, line: int) -> ^ast.Comment_Group {
	nearest: ^ast.Comment_Group
	for comments in file.comments {
		if comments.list[0].pos.line >= line do break
		nearest = comments
	}
	if nearest == nil do return nil
	last := nearest.list[len(nearest.list)-1]
	return nearest if last.pos.line + strings.count(last.text, "\n") + 1 == line else nil
}
