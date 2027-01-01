package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"

/*
Most invariants are what the ensures or the requires says, only for the part that the loop has done so far: 'forall k in 0..<len(a)' becomes 'forall k
in 0..<i'. A clause is taken apart, its preds are opened if they have several parts, and every part is tried with every index that walks.
*/

add_clause :: proc(g: ^Guesses, new: Loop_Candidate, text: string) -> bool {
	new := new
	if new.clause == nil || g.schema in switched_off do return false
	for known in g.found do if verifier.candidates[known.candidate].text == text do return false
	evaluate_candidate(new, g.state, g.state.env[:]) or_return
	new.candidate = add_candidate(text, g.line)
	verifier.candidates[new.candidate].clause, verifier.candidates[new.candidate].schema = new.clause, g.schema
	// 'result' in a clause part means the clause's return value; in a loop it is the variable that is returned, as it
	// is at that point. Keep the name apart from the text, so that a reader is shown 'at == floor(moves, i)' and not
	// 'result == ...' with a sentence attached (a sentence can't be copied into the code, and 'result' reads as the
	// return value of the whole procedure).
	if new.returned.is_known do verifier.candidates[new.candidate].returns = name_of_returned(new.returned)
	for part in nodes_in(new.clause) do verifier.candidates[new.candidate].has_product ||= is_product_node(part)
	append(&g.found, new)
	return true
}

add_part :: proc(g: ^Guesses, node: ^Ast_Node) {
	needs_result := verifier.theorem.has_result && mentions(node, name_of_result(verifier.theorem))
	if needs_result && !g.returned.is_known do return
	new := Loop_Candidate{clause = node, returned = g.returned if needs_result else {}}
	text := text_of_node(node)
	is_about_change := needs_result
	for name, changed in g.changes.names do is_about_change ||= changed && mentions(node, name)
	g.schema = .Clause
	if is_about_change do add_clause(g, new, text)
	for walk in g.walks {
		walk, state := walk, g.state
		node := without_names(node, {walk.index})
		if has_node(node, .Forall) {
			g.schema = .Clause_In_Recursion
			new.clause = in_recursive_calls(node, walk, state)
			add_clause(g, new, fmt.tprintf("%s, for all of them up to %s", text, walk.index))
		}
		new.clause = with_seen(node, walk.over_map) if walk.over_map != "" else nil
		if walk.over_map == "" do for may_be_near in ([2]bool{false, true}) do if new.clause == nil do new.clause = clause_up_to(with_lengths_by_requires(node, walk, state), walk, state, may_be_near)
		g.schema = .Clause_Up_To
		add_clause(g, new, fmt.tprintf("%s, %s %s", text, "up to" if walk.goes_up else "down to", walk.index))
		if new.clause != nil && walk.goes_up && walk.over_map == "" do if shorter := with_shorter_ranges(node, walk, state); shorter != nil && times_named(shorter, walk.index) != times_named(new.clause, walk.index) {
			g.schema = .Clause_In_Range
			add_clause(g, {clause = shorter, returned = new.returned}, fmt.tprintf("%s, in the range up to %s", text, walk.index))
		}
		if new.clause != nil && has_exists(new.clause) {
			is_new := is_as_before(walk.index, g.line)
			if name := name_of_returned(g.returned); needs_result && name != "" do is_new = join_nodes(.And, is_new, is_as_before(name, g.line))
			new.clause = join_nodes(.Or, is_new, new.clause)
			g.schema = .Clause_After_First
			add_clause(g, new, fmt.tprintf("%s, %s %s after the first round", text, "up to" if walk.goes_up else "down to", walk.index))
		}
	}
}

// If it is a pred, then what is inside of it. An equation like len(t) == 2 * len(s) in there isn't true for a part, only what is said about all elements.
clause_up_to :: proc(node: ^Ast_Node, walk: Walk, state: ^State, may_be_near: bool, depth := 0) -> (clause: ^Ast_Node) {
	clause = for_the_part_that_is_done(node, walk, state, may_be_near)
	if clause != nil || depth == 3 do return
	opened := with_bodies_of_preds(node, 1)
	if opened.id != .And do return clause_up_to(opened, walk, state, may_be_near, depth + 1) if opened != node else nil
	for part in conjuncts_of_node(opened) do if says_more_than_numbers(part) {
		one := clause_up_to(part, walk, state, false, depth + 1)
		if one == nil do one = clause_up_to(part, walk, state, true, depth + 1)
		if one != nil do clause = join_nodes(.And, clause, one) if clause != nil else one
	}
	return
}

says_more_than_numbers :: proc(node: ^Ast_Node) -> bool {
	for part in nodes_in(node) do if part.type == .Forall || part.type == .Exists || is_call(part) && part.text != "len" do return true
	return false
}

Walk :: struct {
	index: string,
	ends: []Term,
	goes_up, is_included: bool,
	returned: Returned_After,
	over_map: string, // the name of m, if it goes over a map. Then seen(m) is what is done, see maps.odin
}

walks_of :: proc(loop: Loop, changes: Changes, state: ^State, is_range: bool) -> []Walk {
	walks: [dynamic]Walk
	add_walk :: proc(walks: ^[dynamic]Walk, state: ^State, index: string, end: ^ast.Expr, goes_up, is_included: bool, shift: i64 = 0) {
		be_quiet()
		value, ok := evaluate(end, state)
		if !ok || value.kind != .Int do return
		ends := equal_by_requires(value.ast, state)
		if shift != 0 do for &end in ends do end = simplified(sub(end, int_const(shift)))
		append(walks, Walk{index = index, ends = ends, goes_up = goes_up, is_included = is_included})
	}
	if loop.last != nil do add_walk(&walks, state, loop.index, loop.last, true, true)
	else if is_range do append(&walks, Walk{index = loop.index, ends = equal_by_requires(state.env[len(state.env)-2].value.ast, state), goes_up = true, over_map = loop.over_map})
	else if loop.header.is_known do add_walk(&walks, state, loop.header.name, loop.header.bound, loop.header.goes_up, loop.header.is_included, loop.header.shift)
	else if loop.condition != nil do for comparison in comparisons_in(loop.condition) {
		low, high := plain_name(comparison.low), plain_name(comparison.high)
		if changes.names[low] && stays_the_same(comparison.high, changes) do add_walk(&walks, state, low, comparison.high, true, comparison.is_included)
		if changes.names[high] && stays_the_same(comparison.low, changes) do add_walk(&walks, state, high, comparison.low, false, comparison.is_included)
	}
	// for node := list; node != nil; node = node.next { a[i] = node.value; i += 1 }
	if len(walks) == 0 do for written in find_all(loop.body, ^ast.Assign_Stmt) do if element, is_element := written.lhs[0].derived_expr.(^ast.Index_Expr); is_element {
		index, a := plain_name(element.index), lookup(state.env[:], plain_name(element.expr))
		if a == nil || a.value.kind != .Slice || changes.lengths[a.name] || !changes.names[index] || lookup(state.env[:], index) == nil do continue
		for step in find_all(loop.body, ^ast.Assign_Stmt) do if step.op.kind == .Add_Eq && plain_name(step.lhs[0]) == index && len(walks) == 0 {
			append(&walks, Walk{index = index, ends = equal_by_requires(a.value.len, state), goes_up = true})
		}
	}
	returned := returned_after(loop.statement)
	for &walk in walks do walk.returned = returned
	return walks[:]
}

equal_by_requires :: proc(number: Term, state: ^State) -> []Term {
	be_quiet()
	found: [dynamic]Term
	append(&found, number)
	if len(verifier.memories.tables) > 0 { // rows[y] = make([]int, w), so len(rows[y]) is w
		tables := Swaps{}
		for part in subterms(number) do if table, is_one := verifier.memories.tables[part]; is_one do swap(&tables, part, table)
		if len(tables.from) > 0 do add_once(&found, calculated_length(simplified(swapped(number, tables))))
	}
	if length := calculated_length(number); length != number do for same in ([]Term{length, simplified(length)}) do add_once(&found, same)
	scope := scope_of(state)
	for clause in clauses_with(.Requires) do for node in conjuncts_of_node(clause.prop) do if node.id == .Eq {
		left := evaluate_node(first(node), &scope) or_continue
		right := evaluate_node(node.children[1], &scope) or_continue
		if left.kind != .Int || right.kind != .Int do continue
		if slice.contains(found[:], left.ast) do append(&found, right.ast)
		else if slice.contains(found[:], right.ast) do append(&found, left.ast)
	}
	return found[:]
}

with_lengths_by_requires :: proc(node: ^Ast_Node, walk: Walk, state: ^State) -> ^Ast_Node {
	Known :: struct { length, sum: ^Ast_Node }
	known: [dynamic]Known
	for clause in clauses_with(.Requires) do for part in conjuncts_of_node(clause.prop) do if part.id == .Eq {
		for length, i in part.children do if sum := part.children[1 - i]; length.type == .Func && length.text == "len" && (sum.id == .Plus || sum.id == .Minus) {
			if for_the_part_that_is_done(sum, walk, state) != nil do append(&known, Known{length, sum})
		}
	}
	if len(known) == 0 do return node
	return rewritten(node, &known, proc(known: ^[dynamic]Known, node: ^Ast_Node) -> bool {
		if node.type != .Func || node.text != "len" do return false
		for one in known do if text_of_node(one.length) == text_of_node(node) {
			node^ = one.sum^
			return true
		}
		return false
	})
}

// A copy where the end of the loop is replaced by its index, or only the start of a range if it goes down. Nil if it isn't in there.
for_the_part_that_is_done :: proc(node: ^Ast_Node, walk: Walk, state: ^State, may_be_near := false) -> ^Ast_Node {
	Search :: struct {
		using walk: Walk,
		state: ^State,
		may_be_near, is_changed, next_is_start: bool,
	}
	search := Search{walk = walk, state = state, may_be_near = may_be_near}
	copied := rewritten(node, &search, proc(search: ^Search, node: ^Ast_Node) -> bool {
		is_start := search.next_is_start
		search.next_is_start = node.type == .Var && node.type_name.name == IN_RANGE || node.id == .Leq && last(node).type == .Ident
		could_be := node.type == .Ident || node.type == .Int || node.id == .Plus || node.id == .Minus || node.id == .Divide || node.type == .Func && node.text == "len"
		if !could_be || !search.goes_up && !is_start do return false
		be_quiet()
		scope := scope_of(search.state)
		scope.result = result_after(search.returned, search.state) or_else nil
		value, ok := evaluate_node(node, &scope)
		if !ok do return false
		steps, times: i64
		if !slice.contains(search.ends, value.ast) {
			if !search.may_be_near || value.kind != .Int || node.type == .Int do return false
			is_near := false
			for end in search.ends do if n, is_known := steps_between(value.ast, end); is_known && (n == 0 || n * n == 1 && search.goes_up) do steps, is_near = n, true
			if !is_near && search.goes_up && !search.is_included do times = times_of_end(value.ast, search.walk)
			if !is_near && times == 0 do return false
		}
		search.is_changed = true
		if search.is_included do steps += -1 if search.goes_up else 1
		node^ = {type = .Ident, text = search.index, pos = node.pos, line = node.line}
		if times != 0 do node^ = join_nodes(.Times, make_node(.Int, node.line, fmt.tprintf("%d", times)), new_clone(node^))^
		if steps != 0 do node^ = join_nodes(.Plus if steps > 0 else .Minus, new_clone(node^), make_node(.Int, node.line, fmt.tprintf("%d", abs(steps))))^
		return true
	})
	return copied if search.is_changed else nil
}

times_named :: proc(node: ^Ast_Node, name: string) -> (times: int) { for part in nodes_in(node) do times += int(part.type == .Ident && part.text == name); return }

with_shorter_ranges :: proc(node: ^Ast_Node, walk: Walk, state: ^State) -> ^Ast_Node {
	Search :: struct { walk: Walk, state: ^State, is_changed: bool }
	search := Search{walk, state, false}
	shorter := rewritten(node, &search, proc(search: ^Search, node: ^Ast_Node) -> bool {
		if node.type != .Forall || first(node).type_name.name != IN_RANGE || len(last(node).children) != 2 do return false
		node.children = slice.clone_to_dynamic(node.children[:])
		body := new_clone(last(node)^)
		body.children = slice.clone_to_dynamic(body.children[:])
		node.children[len(node.children)-1] = body
		shorten :: proc(search: ^Search, node: ^^Ast_Node) {
			if shorter := for_the_part_that_is_done(node^, search.walk, search.state, true); shorter != nil do node^, search.is_changed = shorter, true
		}
		for &variable in node.children[:len(node.children)-1] do shorten(search, &variable)
		shorten(search, &body.children[0])
		return true
	})
	return shorter if search.is_changed else nil
}

is_as_before :: proc(name: string, line: int) -> ^Ast_Node {
	return join_nodes(.Eq, make_node(.Ident, line, name), make_node(.Func, line, "at", make_node(.Ident, line, name), make_node(.Ident, line, "#loop")))
}

// Only what the recursive preds in it are about: forall h in 0..<len(a) :: a[h] == how_many(h, i)
in_recursive_calls :: proc(node: ^Ast_Node, walk: Walk, state: ^State) -> ^Ast_Node {
	Search :: struct { walk: Walk, state: ^State, is_changed: bool }
	search := Search{walk = walk, state = state}
	copied := rewritten(node, &search, proc(search: ^Search, node: ^Ast_Node) -> bool {
		if !is_recursive_call(node) do return false
		node.children = slice.clone_to_dynamic(node.children[:])
		for &child in node.children do if other := for_the_part_that_is_done(child, search.walk, search.state); other != nil do child, search.is_changed = other, true
		return true
	})
	return copied if search.is_changed else nil
}
