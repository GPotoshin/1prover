package main

import "core:fmt"
import "core:odin/ast"
import "core:odin/parser"
import "core:path/filepath"
import "core:slice"
import "core:strings"

/*
In the text of a package there are also the ones that it imports, and everything is found by its name. So the names of the others get
the one of their package in front of them, like order.is_sorted, in its own file and in all that import it. A name that several
files of a package declare gets the name of its file after it, like main@search. Only preds aren't, because they can be
overloaded, see find_meanings().
*/

find_names :: proc(definitions: ^Definitions) {
	Name :: struct {
		name: string,
		source: ^Source_File,
		is_private, is_only_here, is_pred: bool,
	}
	names: [dynamic]Name
	for value_decl in value_decls() {
		source := source_of(value_decl.pos.line)
		// Types written in a .1prover file have no Odin file tags.
		who := visibility(source.file.tree, value_decl) if source.file != nil else parser.Private_Flag.Public
		for name in value_decl.names do if plain_name(name) != "_" do append(&names, Name{plain_name(name), source, who != .Public, who == .File, false})
	}
	for named in all_named(definitions) do append(&names, Name{name = named.name, source = source_of(named.line), is_pred = named.kind == .Pred})
	pkg := verifier.sources[len(verifier.sources)-1].owner
	is_in_another_file :: proc(name: Name, all: []Name) -> bool {
		for other in all do if other.name == name.name && other.source != name.source && other.source.owner == name.source.owner {
			if !other.is_pred && (name.is_only_here || !other.is_only_here) do return true
		}
		return false
	}
	in_text := make([]string, len(names))
	for name, i in names {
		in_text[i] = name.name if name.source.owner == pkg else fmt.aprintf("%s%s", name.source.owner.prefix, name.name)
		if !name.is_pred && is_in_another_file(name, names[:]) do in_text[i] = fmt.aprintf("%s@%s", in_text[i], filepath.stem(name.source.path))
	}
	for name, i in names {
		is_only_here := name.is_only_here || strings.contains(in_text[i], "@")
		for &source in verifier.sources {
			if source.owner == name.source.owner && (!is_only_here || &source == name.source) do if in_text[i] != name.name do source.names[name.name] = in_text[i]
			if !name.is_private && !is_only_here do for other in source.imports do if other.owner == name.source.owner && other.owner != nil {
				source.names[fmt.aprintf("%s.%s", other.name, name.name)] = in_text[i]
			}
		}
	}
}

name_in_file :: proc(name: string) -> string { return without_file(name[strings.last_index_byte(name, '.')+1:]) }

without_file :: proc(name: string) -> string { at := strings.index_byte(name, '@'); return name if at < 0 else name[:at] }

// All preds with the name and as many parameters, see evaluate_overloaded(). What is defined in a file hides the same from another file,
// and anything hides the same from built_in.1prover. A constant is a pred without parameters.
find_meanings :: proc(node: ^Ast_Node) {
	here := source_of(node.line)
	if len(verifier.preds) == 0 do return
	has_procedure := find_declaration(node.text) != nil
	found := make([dynamic]^Pred, context.temp_allocator)
	for pred in verifier.preds do if pred.name == node.text && pred.original == nil && len(pred.params) - len(pred.lengths) == len(node.children) && !(pred.is_built_in && has_procedure) {
		if node.type == .Func || pred.is_constant do append(&found, pred)
	}
	if node.type == .Ident && len(found) > 0 do node.type = .Func
	is_hidden :: proc(pred: ^Pred, by: []^Pred, here: ^Source_File) -> bool {
		if source_of(pred.place.line) == here do return false
		for type in pred.types do if strings.contains(type.name, "@") do return true
		for other in by do if other != pred && have_same_types(other, pred) {
			if source_of(other.place.line) == here || pred.is_built_in && !other.is_built_in do return true
		}
		return false
	}
	meanings: [dynamic]^Pred
	for pred in found do if !is_hidden(pred, found[:], here) do append(&meanings, pred)
	node.meanings = meanings[:]
}

Local_Names :: map[string]bool

// Resolve a file-level alias such as MAX_RUNE :: unicode.MAX_RUNE.
// Accept only a unique, public, untyped literal from a platform-matched
// Odin library. Never evaluate arbitrary declarations from another package.
imported_literal :: proc(source: ^Source_File, expr: ^ast.Expr) -> ^ast.Basic_Lit {
	selector, is_selector := strip_parens(expr).derived_expr.(^ast.Selector_Expr)
	if !is_selector do return nil
	prefix := plain_name(selector.expr)
	if prefix == "" || source == nil || source.file == nil do return nil
	// Only actual imports can supply a value used by executable code.
	for other in source.file.tree.imports {
		lib := strings.trim(other.relpath.text, "\"`")
		name := other.name.text if other.name.text != "" else name_of_import(lib)
		if name != prefix || !strings.has_prefix(lib, "core:") do continue
		path := fmt.aprintf("%s/core/%s", strings.trim_right(ODIN_ROOT, "/"), lib[len("core:"):])
		dir := read_directory(path)
		variant: ^ast.Basic_Lit
		for file in dir.odin_files {
			if file.tree == nil do return nil
			for stmt in file.tree.decls {
				d := stmt.derived_stmt.(^ast.Value_Decl) or_continue
				for name in d.names do if plain_name(name) == selector.field.name {
					if variant != nil || d.is_mutable || d.type != nil || len(d.values) != 1 || len(d.names) != 1 || visibility(file.tree, d) != .Public do return nil
					variant = strip_parens(d.values[0]).derived_expr.(^ast.Basic_Lit) or_else nil
					if variant == nil do return nil
				}
			}
		}
		return variant
	}
	return nil
}

rename_code :: proc() -> (ok: bool) {
	Renaming :: struct {
		source: ^Source_File,
		locals: Local_Names,
	}
	rename :: proc(visitor: ^ast.Visitor, node: ^ast.Node) -> ^ast.Visitor {
		if node == nil do return nil
		using renaming := cast(^Renaming)visitor.data
		#partial switch n in node.derived {
		case ^ast.Ident: if new_name, known := source.names[n.name]; known && n.name not_in locals do n.name = new_name
		case ^ast.Selector_Expr:
			if before := plain_name(n.expr); before != "" && before not_in locals {
				if new_name, known := source.names[fmt.tprintf("%s.%s", before, n.field.name)]; known {
					ident := identifier(n, new_name).derived_expr.(^ast.Ident)
					n.derived, n.derived_expr = ident, ident
					return nil
				}
				for other in source.imports do if other.name == before && other.owner != nil do missing_name(other, n.field.name, n.pos.line)
			}
			ast.walk(visitor, n.expr)
			return nil
		case ^ast.Call_Expr:
			if ident, is_ident := n.expr.derived_expr.(^ast.Ident); is_ident do if new_name, known := source.names[ident.name]; known && !locals[ident.name] {
				if value := find_declaration(new_name); value == nil || ident.name not_in locals || is_procedure(value) do ident.name = new_name
			}
		case ^ast.Field:
			ast.walk(visitor, n.type)
			ast.walk(visitor, n.default_value)
			return nil
		case ^ast.Field_Value:
			ast.walk(visitor, n.value)
			return nil
		case ^ast.Enum_Type:
			ast.walk(visitor, n.base_type)
			return nil
		case ^ast.Implicit_Selector_Expr, ^ast.Branch_Stmt, ^ast.Attribute: return nil
		}
		return visitor
	}
	for value_decl in value_decls() do for name in value_decl.names {
		if ident, is_ident := name.derived_expr.(^ast.Ident); is_ident do rename_name(&ident.name, source_of(value_decl.pos.line))
	}
	verifier.declared = {}
	for value_decl in value_decls() {
		source := source_of(value_decl.pos.line)
		if !value_decl.is_mutable && len(value_decl.values) == 1 && len(value_decl.names) == 1 && !strings.contains(plain_name(value_decl.names[0]), "@") {
			expr := value_decl.values[0]
			if literal := imported_literal(source, expr); literal != nil {
				copy := new_clone(literal^)
				copy.pos, copy.end = expr.pos, expr.end
				expr.derived, expr.derived_expr = copy, copy
				source.literal_aliases[plain_name(value_decl.names[0])] = literal.tok.text
			}
		}
		if len(source.names) == 0 do continue
		for value in value_decl.values {
			renaming := Renaming{source, local_names(value)}
			// A member name is not a local in the field types. For example,
			// time in "time: time.Duration" still denotes the imported package.
			if structure, ok := value.derived_expr.(^ast.Struct_Type); ok && structure.poly_params == nil && structure.fields != nil {
				for member in structure.fields.list do for field in member.names do delete_key(&renaming.locals, plain_name(field))
			}
			ast.walk(&ast.Visitor{data = &renaming, visit = rename}, value)
		}
		if value_decl.type != nil do ast.walk(&ast.Visitor{data = &Renaming{source = source}, visit = rename}, value_decl.type)
	}
	return true
}

is_procedure :: proc(value: ^ast.Expr) -> bool {
	#partial switch _ in value.derived_expr {
	case ^ast.Proc_Lit, ^ast.Proc_Group: return true
	}
	return false
}

local_names :: proc(value: ^ast.Node) -> (locals: Local_Names) {
	add :: proc(locals: ^Local_Names, names: ..^ast.Expr) {
		for name in names do if name != nil && plain_name(name) not_in locals do locals[plain_name(name)] = false
	}
	for node in nodes_in(value) do #partial switch n in node.derived {
	case ^ast.Field:
		add(&locals, ..n.names)
		if n.type != nil do #partial switch _ in n.type.derived_expr {
		case ^ast.Proc_Type, ^ast.Poly_Type: for name in n.names do locals[plain_name(name)] = true
		}
	case ^ast.Value_Decl: add(&locals, ..n.names)
	case ^ast.Range_Stmt:
		add(&locals, ..n.vals)
		add(&locals, n.label)
	case ^ast.For_Stmt:          add(&locals, n.label)
	case ^ast.Unroll_Range_Stmt: add(&locals, n.val0, n.val1)
	case ^ast.Type_Switch_Stmt: if tag, is_assignment := n.tag.derived_stmt.(^ast.Assign_Stmt); is_assignment do add(&locals, ..tag.lhs)
	}
	delete_key(&locals, "")
	return
}

missing_name :: proc(from: Import, name: string, line: int) {
	if from.owner.is_collection do return
	for declaration in verifier.file.decls do if source_of(declaration.pos.line).owner == from.owner {
		if _, is_value_decl := declaration.derived_stmt.(^ast.Value_Decl); !is_value_decl && name in local_names(declaration) do return
	}
	verifier.has_missing_names = true
	for value_decl in value_decls() do if source_of(value_decl.pos.line).owner == from.owner {
		for other in value_decl.names do if name_in_file(plain_name(other)) == name {
			tell(.Not_Verified, line, "", "'%s' is private in the package %s", name, from.owner.path)
			return
		}
	}
	tell(.Not_Verified, line, "", "there is no '%s' in the package %s", name, from.owner.path)
}

rename_name :: proc(name: ^string, source: ^Source_File) {
	if source == nil do return
	if new_name, known := source.names[name^]; known do name^ = new_name
}

rename_node :: proc(node: ^Ast_Node, source: ^Source_File, locals: ^Local_Names) {
	if node == nil || .Renamed in node.traversal_flags do return
	node.traversal_flags += {.Renamed}
	#partial switch node.type {
	case .Func, .Ident: if node.id == .None && (!locals[node.text] if node.type == .Func else node.text not_in locals) {
		before := node.text
		node.traversal_flags += {.Global}
		rename_name(&node.text, source)
		find_meanings(node)
		if node.type == .Func && len(node.meanings) == 0 do write_out(node)
		if node.type == .Func && len(node.children) == 1 && is_exact_function(before) && before != node.text {
			if value := find_declaration(node.text); value != nil do if _, is_group := value.derived_expr.(^ast.Proc_Group); is_group do node.text = before
		}
		at := strings.index_byte(before, '.')
		if at > 0 && before == node.text && source != nil && before not_in source.names do for other in source.imports do if other.name == before[:at] && other.owner != nil do missing_name(other, before[at+1:], node.line)
	}
	case .Var, .Convert, .Variant:
		rename_type(&node.type_name, source)
		make_list(&node.type_name, true)
	case .Forall, .Exists, .Let:
		inside: Local_Names
		for name, can_be_called in locals do inside[name] = can_be_called
		if node.type == .Let do inside[node.text] = false
		else do for var in variables_of(node) do inside[var.text] = false
		for child in node.children do rename_node(child, source, &inside)
		return
	}
	for child in node.children do rename_node(child, source, locals)
}

// unchanged(x) is x == old(x), and fits(T, x) is x in min(T)..=max(T), if the code has nothing else with this name.
write_out :: proc(node: ^Ast_Node) {
	if node.text != "unchanged" && node.text != "fits" || find_declaration(node.text) != nil do return
	for list in ([2][]^Pred{verifier.lemmas[:], verifier.axioms[:]}) do for own in list do if own.name == node.text do return
	children := node.children
	switch {
	case node.text == "unchanged" && len(children) == 1:
		node.type, node.id, node.text = .Rel, .Eq, operators[.Eq].text
		node.children = {}
		append(&node.children, children[0], make_node(.Func, node.line, "old", copy_of_tree(children[0])))
	case node.text == "fits" && len(children) == 2 && children[0].type == .Ident:
		end :: proc(name: string, type: ^Ast_Node) -> ^Ast_Node { return make_node(.Func, type.line, name, copy_of_tree(type)) }
		whole := join_nodes(.And, join_nodes(.Leq, end("min", children[0]), children[1]), join_nodes(.Leq, copy_of_tree(children[1]), end("max", children[0])))
		node.type, node.id, node.text, node.children = whole.type, whole.id, whole.text, whole.children
	}
}

rename_type :: proc(type: ^Type_Name, source: ^Source_File) {
	if type.key != nil do rename_type(type.key, source)
	if type.inside != nil do rename_type(type.inside, source)
	else if !type.is_polymorphic && !type.is_procedure do rename_name(&type.name, source)
	for &argument in type.arguments do rename_type(&argument, source)
}

have_same_types :: proc(a, b: ^Pred) -> bool {
	is_same :: proc(a, b: Type_Name) -> bool {
		if len(a.arguments) != len(b.arguments) do return false
		for argument, i in a.arguments do if !is_same(argument, b.arguments[i]) do return false
		if (a.inside == nil) != (b.inside == nil) || a.inside != nil && !is_same(a.inside^, b.inside^) do return false
		return a.name == b.name && a.is_slice == b.is_slice && a.is_pointer == b.is_pointer && a.is_map == b.is_map && a.is_elements == b.is_elements && a.length == b.length
	}
	if len(a.types) != len(b.types) do return false
	for type, i in a.types do if !is_same(type, b.types[i]) do return false
	return true
}

rename_clause :: proc(clause: ^Clause, locals: ^Local_Names) {
	source := source_of(clause.line)
	rename_node(clause.prop, source, locals)
	if clause.type == .Ghost && !clause.is_new do rename_name(&clause.target, source)
}

rename_inside :: proc(pred: ^Pred) {
	source := source_of(pred.place.line)
	locals: Local_Names
	for param in pred.params do locals[param] = true
	rename_node(pred.body, source, &locals)
	rename_node(pred.decreases, source, &locals)
	rename_node(pred.requires, source, &locals)
	for &clause in pred.hints do rename_clause(&clause, &locals)
}

rename_definitions :: proc(definitions: ^Definitions) {
	all := ([3][]^Pred{definitions.preds[:], definitions.axioms[:], definitions.lemmas[:]})
	for list in all do for pred in list {
		source := source_of(pred.place.line)
		rename_name(&pred.name, source)
		pred.place.text = pred.name
		for &type in pred.types {
			rename_type(&type, source)
			make_list(&type)
		}
		rename_type(&pred.result, source)
		make_list(&pred.result, true)
	}
	for list in all do for pred in list do rename_inside(pred)
	for &type in definitions.types {
		source := source_of(type.place.line)
		rename_name(&type.name, source)
		rename_type(&type.alias, source)
		make_list(&type.alias, true)
	}
	for &ghost in definitions.ghosts {
		source := source_of(ghost.place.line)
		rename_name(&ghost.name, source)
		rename_type(&ghost.type, source)
		make_list(&ghost.type, true)
	}
	for &invariant in definitions.type_invariants {
		if len(invariant.clauses) == 0 do continue
		rename_name(&invariant.name, source_of(invariant.clauses[0].line))
		locals: Local_Names
		if value := find_declaration(invariant.name); value != nil do locals = local_names(value)
		locals["it"] = false
		for &clause in invariant.clauses do rename_clause(&clause, &locals)
	}
}

rename_theorem :: proc(theorem: ^Theorem) {
	source := source_of(theorem.line)
	theorem.key = theorem.name
	rename_name(&theorem.key, source)
	theorem.name = without_file(theorem.key)
	locals := local_names(theorem.lit)
	for ghost in theorem.ghosts do for clause in ghost.clauses {
		if clause.type == .Label || clause.type == .Ghost && clause.is_new do locals[clause.target] = false
	}
	if theorem.lit != nil do for label in labels_in(theorem.lit.body) do locals[label.name] = false
	for &clause in theorem.spec.clauses do rename_clause(&clause, &locals)
	for _, &spec in theorem.loops do for &clause in spec.clauses do rename_clause(&clause, &locals)
	for ghost in theorem.ghosts do for &clause in ghost.clauses do rename_clause(&clause, &locals)
}

// 'when MODE == .Small { LIMIT :: 10 }' outside of all procedures: what is in the branch that is taken is declared like everything else.
// All names are still the ones from the files, and two of them can have the same one. So each file only sees what is there for it.
choose_declarations :: proc() {
	sources: [dynamic]^Source_File
	for declaration in verifier.file.decls do if _, is_when := declaration.derived_stmt.(^ast.When_Stmt); is_when do add_once(&sources, source_of(declaration.pos.line))
	all := verifier.file.decls
	for source in sources {
		verifier.file.decls, verifier.records, verifier.enumerations, verifier.literals = {}, {}, {}, {}
		for declaration in all do if source_of(declaration.pos.line) == source do append(&verifier.file.decls, declaration)
		for declaration in all do if other := source_of(declaration.pos.line); other != source && other.owner == source.owner {
			value_decl := declaration.derived_stmt.(^ast.Value_Decl) or_continue
			if visibility(other.file.tree, value_decl) != .File do append(&verifier.file.decls, declaration)
		}
		for again := true; again; {
			again = false
			for i := 0; i < len(verifier.file.decls); i += 1 {
				verifier.declared.count = -1
				choice := verifier.file.decls[i].derived_stmt.(^ast.When_Stmt) or_continue
				condition := constant(choice.cond)
				if condition.type == nil || condition.kind != .Bool do continue
				value := simplified(condition.ast)
				if value != true_formula && value != false_formula do continue // it depends on the build
				verifier.file.decls[i], again = ast.new(ast.Empty_Stmt, choice.pos, choice.end), true
				chosen := choice.body if value == true_formula else choice.else_stmt
				if chosen == nil do continue
				if block, is_block := chosen.derived_stmt.(^ast.Block_Stmt); is_block {
					append(&verifier.file.decls, ..block.stmts)
					append(&all, ..block.stmts)
				} else do append(&verifier.file.decls, chosen)
			}
		}
		start_z3() // the types will be read again, and Z3 takes a name only once
	}
	verifier.file.decls, verifier.declared.count = all, -1
	if len(sources) > 0 do verifier.records, verifier.enumerations, verifier.literals = {}, {}, {}
}

// A procedure, type or constant inside of a procedure becomes a declaration of the package: 'sum' inside of solve() is 'sum@solve'. A
// procedure without a name, like in sort_by(a, proc(x, y: int) -> bool { ... }), gets one.
move_out_declarations :: proc() {
	Search :: struct {
		outer: string,
		names: map[string]bool,
	}
	search: Search
	visitor := ast.Visitor{data = &search, visit = proc(visitor: ^ast.Visitor, node: ^ast.Node) -> ^ast.Visitor {
		if node == nil do return nil
		search := cast(^Search)visitor.data
		#partial switch n in node.derived {
		case ^ast.Block_Stmt: n.stmts = without_constants(search, n, n.stmts)
		case ^ast.Case_Clause: n.body = without_constants(search, n, n.body)
		case ^ast.Call_Expr: for &arg in n.args do if lit, is_proc := arg.derived_expr.(^ast.Proc_Lit); is_proc && lit.body != nil {
			name := fmt.aprintf("procedure_%d_%d", line_in_file(arg.pos.line), arg.pos.column)
			declaration := ast.new(ast.Value_Decl, arg.pos, arg.end)
			declaration.names, declaration.values = slice.clone([]^ast.Expr{identifier(arg, name)}), slice.clone([]^ast.Expr{arg})
			append(&verifier.file.decls, declaration)
			arg = identifier(arg, name)
		}
		}
		return visitor
	}}
	without_constants :: proc(search: ^Search, block: ^ast.Node, statements: []^ast.Stmt) -> []^ast.Stmt {
		kept: [dynamic]^ast.Stmt
		for statement in statements {
			value_decl, is_value_decl := statement.derived_stmt.(^ast.Value_Decl)
			if is_value_decl && !value_decl.is_mutable && can_move(search, block, value_decl) {
				if value_decl.docs != nil && is_statement(value_decl.docs) do value_decl.docs = nil
				append(&verifier.file.decls, statement)
			}
			else do append(&kept, with_known_elements(statement))
		}
		return kept[:]
	}
	is_statement :: proc(comment: ^ast.Comment_Group) -> bool {
		_, _, clauses := strings.partition(comment.list[0].text, "@Verif")
		words := strings.fields(clauses, context.temp_allocator)
		if len(words) > 0 && words[0] == "@Real" do words = words[1:]
		return len(words) > 0 && (words[0] == "ghost" || words[0] == "assert" || words[0] == "use" || words[0] == "label")
	}
	can_move :: proc(search: ^Search, block: ^ast.Node, value_decl: ^ast.Value_Decl) -> bool {
		for name in value_decl.names {
			new_name := fmt.tprintf("%s@%s", plain_name(name), search.outer)
			if search.names[new_name] || count_declarations(block, plain_name(name)) != 1 do return false
		}
		for name in value_decl.names {
			new_name := fmt.aprintf("%s@%s", plain_name(name), search.outer)
			search.names[new_name] = true
			rename_uses(block, plain_name(name), new_name)
		}
		return true
	}
	for i := 0; i < len(verifier.file.decls); i += 1 {
		value_decl := verifier.file.decls[i].derived_stmt.(^ast.Value_Decl) or_continue
		for value, j in value_decl.values do if lit, is_proc := value.derived_expr.(^ast.Proc_Lit); is_proc && lit.body != nil {
			search.outer = plain_name(value_decl.names[j])
			ast.walk(&visitor, lit.body)
		}
	}
}

with_known_elements :: proc(statement: ^ast.Stmt) -> ^ast.Stmt {
	if unrolled, is_unrolled := statement.derived_stmt.(^ast.Unroll_Range_Stmt); is_unrolled { // it does the same as any other loop
		loop := ast.new(ast.Range_Stmt, statement.pos, statement.end)
		loop.label, loop.expr, loop.body = unrolled.label, unrolled.expr, unrolled.body
		loop.vals = slice.clone([]^ast.Expr{unrolled.val0, unrolled.val1}[:2 if unrolled.val1 != nil else 1 if unrolled.val0 != nil else 0])
		return with_known_elements(loop)
	}
	loop, is_range := statement.derived_stmt.(^ast.Range_Stmt)
	if !is_range do return statement
	name_elements(loop)
	return count_through(loop)
}

// In for &x, i in a { ... } x is only another name for a[i].
name_elements :: proc(loop: ^ast.Range_Stmt) {
	if len(loop.vals) == 0 do return
	reference, is_reference := loop.vals[0].derived_expr.(^ast.Unary_Expr)
	if !is_reference || reference.op.kind != .And do return
	name, elements, index := plain_name(reference.expr), plain_name(loop.expr), plain_name(loop.vals[1]) if len(loop.vals) > 1 else "_"
	if name == "" || elements == "" || index == "" do return
	if index == "_" do index = fmt.aprintf("index_of_%s", name)
	for used in ([]string{name, elements, index}) do if count_declarations(loop.body, used) > 0 do return
	for assignment in find_all(loop.body, ^ast.Assign_Stmt) {
		for changed in assignment.lhs do if plain_name(changed) == elements || plain_name(changed) == index do return
	}
	new_name := fmt.aprintf("&%s", name)
	rename_uses(loop.body, name, new_name)
	for used in find_all(loop.body, ^ast.Ident) do if used.name == new_name {
		element := ast.new(ast.Index_Expr, used.pos, used.end)
		element.expr, element.index = identifier(used, elements), identifier(used, index)
		used.derived, used.derived_expr = element, element
	}
	loop.vals = slice.clone([]^ast.Expr{identifier(reference, "_"), identifier(reference, index)})
}

// #reverse for x, i in a { ... } is for i := len(a) - 1; i >= 0; i -= 1 { x := a[i]; ... }
// for x in a[low:high] { ... } is for i in low..<low + len(a[low:high]) { x := a[i]; ... }
made_code: string
count_through :: proc(loop: ^ast.Range_Stmt) -> ^ast.Stmt {
	range := strip_parens(loop.expr)
	part, is_part := range.derived_expr.(^ast.Slice_Expr)
	if !loop.reverse && !is_part do return loop
	names := [2]string{"_", "_"}
	for value, i in loop.vals do if i < 2 do names[i] = plain_name(value)
	low, high, first := "0", fmt.tprintf("len(%s)", code_of(range)), ""
	index := names[1]
	if numbers, is_range := range.derived_expr.(^ast.Binary_Expr); is_range && (numbers.op.kind == .Range_Half || numbers.op.kind == .Range_Full || numbers.op.kind == .Ellipsis) {
		low, high, index = code_of(numbers.left), fmt.tprintf("(%s)%s", code_of(numbers.right), "" if numbers.op.kind == .Range_Half else " + 1"), names[0]
	} else {
		elements := plain_name(part.expr if is_part else range)
		if elements == "" || names[0] == "" || names[1] == "" do return loop
		if is_part do for used in find_all(range, ^ast.Ident) do for written in find_all(loop.body, ^ast.Assign_Stmt) do for target in written.lhs do if plain_name(target) == used.name do return loop
		start := fmt.tprintf("(%s) + ", code_of(part.low)) if is_part && part.low != nil else ""
		if index == "_" {
			// Nobody knows this one, so it can be the place in the whole slice. That is easier to understand in a message.
			index = fmt.tprintf("index_of_%s", names[0] if names[0] != "_" else elements)
			if start != "" do low, high, start = fmt.tprintf("(%s)", code_of(part.low)), fmt.tprintf("%s%s", start, high), ""
		}
		if names[0] != "_" do first = fmt.tprintf("%s := %s[%s%s]", names[0], elements, start, index)
	}
	header := fmt.tprintf("%s in %s..<%s", index, low, high) if !loop.reverse else fmt.tprintf("%s := %s - 1; %s >= %s; %s -= 1", index, high, index, low, index)
	code := fmt.aprintf("package p\nf :: proc() {{ for %s {{\n%s\n} }", header, first)
	made := ast.File{src = code, fullpath = verifier.file.fullpath}
	p := parser.Parser{flags = {.Optional_Semicolons}}
	if !parser.parse_file(&p, &made) do return loop
	offset := len(verifier.file.src) + len(made_code)
	made_code = strings.concatenate({made_code, code})
	for node in nodes_in(made.decls[0]) {
		node.pos.offset, node.end.offset = node.pos.offset + offset, node.end.offset + offset
		node.pos.line, node.end.line = loop.pos.line, loop.pos.line
	}
	new_loop := find_loops(made.decls[0])[0]
	made_body: ^ast.Stmt
	#partial switch s in new_loop.derived_stmt {
	case ^ast.For_Stmt:
		made_body, s.label = s.body, loop.label
		for statement in ([]^ast.Stmt{s.init, s.post}) do statement.pos, statement.end = loop.pos, loop.end
	case ^ast.Range_Stmt: made_body, s.label = s.body, loop.label
	}
	body := made_body.derived_stmt.(^ast.Block_Stmt)
	inner, is_block := loop.body.derived_stmt.(^ast.Block_Stmt)
	for statement in ([]^ast.Stmt{new_loop, body}) do statement.pos, statement.end = loop.pos, loop.end
	body.open, body.close = loop.body.pos, loop.body.end
	for statement in body.stmts do statement.pos, statement.end = loop.body.pos, loop.body.pos
	body.stmts = slice.concatenate([][]^ast.Stmt{body.stmts, inner.stmts if is_block else {loop.body}})
	if is_block do body.pos, body.end, body.open, body.close, body.uses_do = inner.pos, inner.end, inner.open, inner.close, inner.uses_do
	return new_loop
}

identifier :: proc(like: ^ast.Node, name: string) -> ^ast.Expr {
	made := ast.new(ast.Ident, like.pos, like.end)
	made.name = name
	return made
}

count_declarations :: proc(node: ^ast.Node, name: string) -> (count: int) {
	for part in nodes_in(node) {
		names: []^ast.Expr
		#partial switch n in part.derived {
		case ^ast.Value_Decl: names = n.names
		case ^ast.Range_Stmt: names = n.vals
		case ^ast.Field:      names = n.names
		}
		for other in names do if other != nil && plain_name(other) == name do count += 1
	}
	return
}

rename_uses :: proc(node: ^ast.Node, name, new_name: string) {
	names := [2]string{name, new_name}
	walk(node, &names, visit)
	visit :: proc(names: ^[2]string, node: ^ast.Node) -> bool {
		#partial switch n in node.derived {
		case ^ast.Ident: if n.name == names[0] do n.name = names[1]
		case ^ast.Selector_Expr:
			walk(n.expr, names, visit)
			return false
		case ^ast.Field_Value:
			walk(n.value, names, visit)
			return false
		case ^ast.Struct_Type:
			for field in n.fields.list do walk(field.type, names, visit)
			return false
		case ^ast.Enum_Type, ^ast.Implicit_Selector_Expr: return false
		}
		return true
	}
}

is_moved_out :: proc(outer: ^ast.Proc_Lit, comment: ^ast.Comment_Group) -> bool {
	for value_decl in value_decls() {
		if value_decl.pos.offset <= outer.body.pos.offset || value_decl.end.offset > outer.body.end.offset do continue
		if value_decl.docs == comment || comment.pos.offset > value_decl.pos.offset && comment.pos.offset < value_decl.end.offset do return true
	}
	return false
}

// f(x, scale = 2) becomes f(x, 0, 2) if the second parameter has the default 0. So nobody else has to think about that.
complete_calls :: proc() {
	types: map[string]^ast.Proc_Type
	for value_decl in value_decls() {
		if !value_decl.is_mutable do for value, i in value_decl.values do if lit, is_proc := value.derived_expr.(^ast.Proc_Lit); is_proc do types[plain_name(value_decl.names[i])] = lit.type
	}
	walk(verifier.file, &types, proc(types: ^map[string]^ast.Proc_Type, node: ^ast.Node) -> bool {
		if call, is_call := node.derived.(^ast.Call_Expr); is_call do if type := types[plain_name(call.expr)]; type != nil && type.params != nil do complete_call(call, type)
		return true
	})
}

complete_call :: proc(call: ^ast.Call_Expr, type: ^ast.Proc_Type) {
	names: [dynamic]string
	args: [dynamic]^ast.Expr
	if last := type.params.list[len(type.params.list)-1] if len(type.params.list) > 0 else nil; last != nil && last.type != nil do if rest, is_variadic := last.type.derived_expr.(^ast.Ellipsis); is_variadic {
		put_together(call, type, rest)
	}
	for field in type.params.list do for name in field.names {
		append(&names, plain_name(name))
		left_out: ^ast.Expr
		if field.default_value != nil {
			tag := ast.new(ast.Tag_Expr, call.pos, call.end)
			tag.op.text, tag.expr = DEFAULT if field.type != nil else DEFAULT_WITH_TYPE, field.default_value
			left_out = tag
		}
		append(&args, left_out)
	}
	if len(call.args) > len(args) do return
	for arg, i in call.args {
		named, is_named := arg.derived_expr.(^ast.Field_Value)
		position, is_known := i, true
		if is_named do position, is_known = slice.linear_search(names[:], plain_name(named.field))
		if !is_known do return
		args[position] = named.value if is_named else arg
	}
	if !slice.contains(args[:], nil) do call.args = args[:]
}

// sum(1, 2, 3) is sum([]int{1, 2, 3}), and sum(..a) is sum(a).
put_together :: proc(call: ^ast.Call_Expr, type: ^ast.Proc_Type, rest: ^ast.Ellipsis) {
	before := -1
	for field in type.params.list do before += len(field.names)
	if call.ellipsis.kind == .Ellipsis {
		if len(call.args) == before + 1 do call.ellipsis = {}
		return
	}
	named := 0
	for arg in call.args do if _, is_one := arg.derived_expr.(^ast.Field_Value); is_one do named += 1
	if named > 0 || len(call.args) < before do return
	pos := call.args[before].pos if len(call.args) > before else call.pos
	elements, of := ast.new(ast.Comp_Lit, pos, call.end), ast.new(ast.Array_Type, rest.pos, rest.end)
	of.elem, elements.type, elements.elems = rest.expr, of, call.args[before:]
	call.args = slice.concatenate([][]^ast.Expr{call.args[:before], {elements}})
}

DEFAULT :: "#default"
DEFAULT_WITH_TYPE :: "#default with type"
