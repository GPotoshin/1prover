package main

import "core:fmt"
import "core:odin/ast"
import "core:odin/tokenizer"
import "core:slice"
import "core:strings"
import "core:time"
import "z3"

/*
The clauses of procedures are proved by symbolic execution: the body is run on unknown parameters, and everything that has to be true
on the way becomes a Check path ==> cond, which holds if Z3 can't satisfy its negation. These are

	- the ensures clauses at every return, and the requires clauses of a called procedure. After the call only its ensures are known.
	- the invariants, before a loop and after any iteration. After the loop only they and the negated condition are known.
	- the bounds of every index, that nothing is divided by zero, and that unreachable() and panic() are never reached
	- with a decreases clause, that every iteration and every recursive call makes something smaller

A lemma is proved the same way without a body, and it can use itself for something smaller: for all of that, or only for what it says
with 'use itself(...)'.

Everything that isn't supported has to end in unsupported(), never in a wrong formula.
*/

Theorem :: struct {
	name: string,
	key: string, // the name in the text of the package, no other one has the same, see names.odin
	owner: ^Package,
	real: ^Theorem,
	facts: []Fact,
	schemas: [Schema]Schema_Count,
	strategies: [Strategy]Strategy_Count,
	lit: ^ast.Proc_Lit,
	lemma: ^Pred,
	offset, line: int,
	is_discovered, is_about_axioms: bool,
	using signature: Signature,
	using written: Written,
	using progress: Progress,
	using used_in_clauses: Used_In_Clauses,
}

Signature :: struct {
	params: []Param,
	result: Param,
	results: []Param,
	type_names: map[string]^Type,
	has_result, has_names, supported: bool,
}

Written :: struct {
	spec: Spec,
	loops: map[int]Spec,
	ghosts: [dynamic]Ghost,
	constants: map[string]^ast.Expr,
	changed: map[string]bool,
	resized: map[string]bool, // the ones of them that are a ^[dynamic]T and may get another length
	disjoint, changed_ghosts: map[string]bool,
	is_failure_in_cache, is_outdated, is_marked, trusted, may_be_stopped: bool,
}

Proof_State :: enum u8 {
	Not_Needed,
	Not_Tried,
	Postponed,
	Not_Proved,
	Proved,
	In_Cache,
}

is_proved :: proc(theorem: ^Theorem) -> bool { return theorem.state == .Proved || theorem.state == .In_Cache }

Progress :: struct {
	state: Proof_State,
	calls: [dynamic]^Theorem,
	calls_at_start: []^Theorem,
	found: map[^Theorem]bool,
	relies_on: [dynamic]^Pred,
	endings: []Way_To_End,
	found_axioms: map[^Pred]bool,
	guesses: []string,
	how: How,
	entry: ^Log_Entry,
	together: []^Theorem, // the lemmas that are proved at the same time as this one, see prove_together()
	way: ^Ast_Node, // what gets smaller then
	time_before, time: time.Duration,
	known_below: int,
	is_right_together, was_together: bool,
	is_wrong, is_reliable, may_not_end, has_floats, has_bits, is_second_try, has_failed, was_explored, was_run: bool,
	unseen: int, // how many clauses no run says anything about, with -try
}

Ghost :: struct {
	offset: int,
	clauses: [dynamic]Clause,
}

Label :: struct {
	name: string,
	env: []Binding,
}

State :: struct {
	env: [dynamic]Binding,
	path: Term,
	labels: [dynamic]Label,
	round: ^Round,
	abstract: bool, // some values are only known from clauses, because of a loop or a call
}

Check :: struct {
	path, condition: Term,
	line: int,
	what: string,
	env: []Binding,
	locals: []Binding, // like env, but also at a return, where env only has what the caller knows
	result: Value,
	round: ^Round,
	candidate: int,
	way: int, // in verifier.inductions
	abstract, has_facts: bool,
	is_about_requires: bool, // proved would be bad, because then no input satisfies them
}

Limited_Type :: struct {
	type: ^Type,
	fact: Term,
}

Proof :: struct {
	measure: []Term,
	depth_facts: [dynamic]Term,
	checks: [dynamic]Check,
	candidates: [dynamic]Candidate,
	loops: int, // so many were executed
	endings: [dynamic]^Ending,
	ending: ^Ending,
	eventual: ^Value, // the result, for an invariant
	ways: []^Ast_Node, // what could get smaller. A nil is for a lemma that says itself where it uses itself
	inductions: [dynamic]Induction, // for the first one of these, and for the others as soon as they are tried
	helper: Helper,
	has_open_candidates: bool,
	worlds: [dynamic][]bool, // the candidates that were used at some time, see proofs.odin
	runs: Runs,
	runs_job: Runs_Job,
	rival: Rival,
	numbers_to_try: []i128, // by the next runs, see runs_like_examples
	has_tried_examples, wants_cores: bool,
	proof_started: time.Tick,
	slowest_check: Spot,
	parent: int,
	is_lean, is_patient, is_one_of_many: bool,
	questions: map[^z3.Func_Decl]bool, // the hidden preds like is_prime(n), with a quantifier about numbers
}

// The first part is about the package and is ready before any proof starts. Every theorem has its own process, with its own copy.
Verifier :: struct {
	path: string,
	key: string, // of its cache, see load_package()
	file: ^ast.File,
	sources: []Source_File,
	procs, helpers, lemma_theorems, all: []^Theorem,
	rules: [dynamic]Known_Result,
	is_rule: map[^Theorem]bool,
	used_rules: map[Term]bool,
	looked_for_rules: bool,
	procs_named, helpers_named: map[string]^Theorem,
	about_axioms: ^Theorem,
	has_missing_names, has_maps, looked_for_maps: bool,
	using definitions: Definitions,
	cache: Cache,
	using proof: Proof,
	using execution: Execution,
	using known_types: Known_Types,
	using quantified: Quantified,
	using hard_parts: Hard_Parts,
	using reals: Reals,
	using known_facts: Known_Facts,
	using defined_procedures: Defined_Procedures,
	strings: Strings,
}

verifier: ^Verifier

relied_on :: proc(theorem: ^Theorem) -> []^Theorem {
	found: [dynamic]^Theorem
	append(&found, real(theorem))
	for i := 0; i < len(found); i += 1 do for callee in found[i].calls do add_once(&found, real(callee))
	return found[:]
}

is_chosen :: proc(name: string) -> bool {
	names := options.only
	if names == "" do return true
	for chosen in strings.split_iterator(&names, ",") do if strings.trim_space(chosen) == name do return true
	return false
}

clauses_of :: proc(theorem: ^Theorem) -> []^Clause {
	clauses: [dynamic]^Clause
	add :: proc(clauses: ^[dynamic]^Clause, more: []Clause) { for &clause in more do append(clauses, &clause) }
	if theorem.lemma != nil do add(&clauses, theorem.lemma.hints[:])
	else {
		add(&clauses, theorem.spec.clauses[:])
		for loop in find_loops(theorem.lit.body) do if spec, has_clauses := &theorem.loops[loop.pos.offset]; has_clauses do add(&clauses, spec.clauses[:])
		for &ghost in theorem.ghosts do add(&clauses, ghost.clauses[:])
	}
	return clauses[:]
}

clauses_with :: proc(type: Clause_Type) -> []Clause {
	found: [dynamic]Clause
	for clause in verifier.theorem.spec.clauses do if clause.type == type do append(&found, clause)
	return found[:]
}

line_of :: proc(theorem: ^Theorem) -> int { return theorem.lit.pos.line if theorem.lemma == nil else theorem.lemma.place.line }

AXIOMS :: "the axioms"

// If all of the axioms together are impossible then they would prove anything, so this looks for a proof of that.
execute_axioms :: proc() -> bool {
	theorem := verifier.theorem
	state := State{path = true_formula}
	for closed in ([2]bool{true, false}) do for axiom in verifier.axioms {
		scope := Scope{theorem = theorem, may_use = true, closed = closed}
		use := make_call(axiom.place.line, axiom.name, axiom.params[:])
		says: Value
		if len(axiom.params) == 0 do says = evaluate_node(use, &scope) or_return
		else {
			all := for_all_parameters(axiom, use)
			says = evaluate_quantifier(all, last(all), &scope) or_return
		}
		assume(&state, says.ast)
		some := Scope{theorem = theorem, may_use = true, closed = closed}
		env: [dynamic]Binding
		for name, i in axiom.params {
			type := named_type(axiom.place, axiom.types[i]) or_return
			append(&env, Binding{name = name, value = fresh(&state, name, type)})
		}
		some.env = env[:]
		assume(&state, (evaluate_node(use, &some) or_return).ast)
	}
	theorem.state = .Not_Proved
	must_be_true(&state, false_formula, line_of(theorem), "the axioms contradict each other")
	return true
}

// Everything is assumed that smaller parameters would make true, if there is a decreases.
execute_lemma :: proc() -> bool {
	theorem, lemma := verifier.theorem, verifier.theorem.lemma
	verifier.inductions, verifier.ways = nil, nil
	for name in names_in(lemma) do theorem.type_names[name] = unknown_type(name)
	verifier.type_names = theorem.type_names
	types := make([]^Type, len(lemma.params))
	for name, i in lemma.types do types[i] = named_type(lemma.place, name, allow_slice = true) or_return
	state := State{path = true_formula}
	for name, i in lemma.params do append(&state.env, Binding{name = name, value = fresh(&state, name, types[i])})
	verifier.entry = slice.clone(state.env[:])
	scope := Scope{theorem = theorem, env = state.env[:]}
	if ways := ways_to_get_smaller(theorem); len(ways) > 0 {
		verifier.measure = evaluate_measure(ways[0], &scope) or_return
		for fact in verifier.depth_facts do assume(&state, fact)
		names_itself := false
		for clause in lemma.hints {
			node := clause.prop
			for node.type == .Forall || node.id == .Implies do node = last(node)
			names_itself ||= !clause.is_off && clause.type == .Use && is_call(node) && node.text == theorem.key
		}
		// First with nothing but that, and what else is assumed has to get smaller in the same way.
		verifier.ways = slice.clone([]^Ast_Node{nil, ways[0]}) if names_itself else ways
		if len(lemma.params) > 0 do append(&verifier.inductions, induction_by(verifier.ways[0], &scope) or_return)
	}
	says := lemma.body
	facts := false
	if says.id == .Implies {
		verifier.clause_has_facts = false
		requires := evaluate_node(says.children[0], &scope) or_return
		if requires.kind != .Bool do return clause_error(says.children[0], "a lemma has to be a proposition")
		assume(&state, requires.ast)
		facts = verifier.clause_has_facts
		says = last(says)
	}
	for clause in lemma.hints do if !clause.is_off {
		condition := evaluate_clause(clause, &scope) or_return
		if clause.type == .Assert do must_be_true(&state, condition, clause.prop.line, fmt.tprintf("the '%s' fails", clause.text), facts || verifier.clause_has_facts)
		assume(&state, condition)
	}
	for node in conjuncts_of_node(says) {
		verifier.clause_has_facts = false
		value, is_right := evaluate_node(node, &scope)
		if is_right && value.kind != .Bool do is_right = clause_error(node, "a lemma has to be a proposition")
		if !is_right do return not_verified(line_of(theorem), "some of what it says is broken")
		must_be_true(&state, value.ast, node.line, NOT_ALWAYS_TRUE, facts || verifier.clause_has_facts)
	}
	finish_facts()
	theorem.state = .Not_Proved
	return true
}

execute_procedure :: proc() -> bool {
	theorem := verifier.theorem
	if theorem.is_outdated do return not_verified(line_of(theorem), "its code has changed since its clauses were written, see above")
	if theorem.spec.broken do return not_verified(line_of(theorem), "some of its clauses are broken")
	if !theorem.supported do return false
	verifier.type_names = theorem.type_names
	start := State{path = true_formula}
	for param, i in theorem.params {
		append(&start.env, Binding{name = param.name, value = fresh_real(&start, param.name, param.type)})
		for other in theorem.params[:i] {
			if param.type.kind != .Slice || other.type.kind != .Slice || !theorem.changed[param.name] && !theorem.changed[other.name] do continue
			if theorem.disjoint[param.name] && theorem.disjoint[other.name] || !may_overlap(param.type.element, other.type.element) do continue
			return unsupported(theorem.lit.pos, "changing a slice without 'requires is_disjoint(%s, %s)', because they may overlap,", other.name, param.name)
		}
	}
	for param, i in theorem.params do if known := known_constant(theorem, param); known != nil do start.env[i].value.ast = known
	ghosts := fresh_ghosts(&start)
	verifier.entry = with_ghosts(start.env[:], ghosts)
	append_named_results(&start, theorem)
	append(&start.env, ..ghosts)
	nensures := 0
	scope := Scope{theorem = theorem, env = verifier.entry, old = verifier.entry}
	if theorem.trusted {
		theorem.state = .Not_Proved
		return true
	}
	for clause in theorem.spec.clauses do if !clause.is_off {
		switch clause.type {
		case .Trusted:
		case .Decreases:
			if verifier.measure != nil do return not_verified(line_of(theorem), "there can only be one decreases")
			verifier.measure = evaluate_measure(clause.prop, &scope) or_return
		case .Requires:
			if says_disjoint(clause) do continue
			assume(&start, evaluate_clause(clause, &scope) or_return)
			verifier.requires_facts ||= verifier.clause_has_facts
		case .Ensures: nensures += 1
		case .Invariant: return not_verified(line_of(theorem), "an invariant belongs to a loop")
		case .Where:
		case .Assert, .Use, .Label, .Ghost: return not_verified(line_of(theorem), "assert, use, label and ghost belong into the procedure")
		}
	}
	if has_requires(theorem) do append(&verifier.checks, Check{path = start.path, condition = false_formula, line = theorem.lit.pos.line, is_about_requires = true, has_facts = verifier.requires_facts})
	if verifier.measure == nil && theorem.runs[theorem] {
		verifier.ending = ending_of_recursion(theorem)
		start_ending(verifier.ending, verifier.entry)
		append(&verifier.endings, verifier.ending)
	}
	body := theorem.lit.body.derived_stmt.(^ast.Block_Stmt)
	states: [dynamic]State
	append(&states, start)
	states = execute_statements(body.stmts, states, body.pos.offset, body.close.offset) or_return
	if len(states) > 0 && theorem.has_result do return unsupported(body.close, "a missing return")
	for &state in states do execute_return(&state, {}, body.close.line) or_return
	if nensures == 0 && len(verifier.checks) == (1 if has_requires(theorem) else 0) && !theorem.in_clauses && !theorem.is_marked {
		return not_verified(line_of(theorem), "there is nothing to prove, it has no ensures")
	}
	finish_facts()
	theorem.state = .Not_Proved
	return true
}

unsupported :: proc(pos: tokenizer.Pos, what: string, args: ..any) -> (ok: bool) {
	return not_verified(pos.line, "%s isn't supported", fmt.tprintf(what, ..args) if len(args) > 0 else what)
}

quoted :: proc(node: ^ast.Node) -> string {
	code := code_of(node)
	line := strings.trim_space(code[:strings.index_byte(code, '\n')] if strings.contains(code, "\n") else code)
	return fmt.tprintf("'%s'", line)
}

// A read-only parameter can expose scalar fields even when, for example,
// a slice elsewhere in the struct has no representation. Use a distinct
// datatype with an opaque remainder, so matching visible fields never
// implies equality of the original structs. No constructor has this type.
parameter_type :: proc(theorem: ^Theorem, expr: ^ast.Expr, field: ^ast.Field) -> (type: ^Type, ok: bool) {
	if theorem.trusted || theorem.in_clauses || theorem.lit.body == nil || len(field.names) != 1 ||
	   !theorem.is_marked && len(theorem.spec.clauses) == 0 { return read_type(expr, field.pos) }
	quiet := verifier.is_quiet
	verifier.is_quiet = true
	type, ok = read_type(expr, field.pos)
	verifier.is_quiet = quiet
	if ok do return
	if view := scalar_view(theorem.lit, expr, plain_name(field.names[0])); view != nil do return view, true
	return read_type(expr, field.pos)
}

scalar_view :: proc(lit: ^ast.Proc_Lit, expr: ^ast.Expr, param: string) -> ^Type {
	base := expr
	pointer, is_pointer := expr.derived_expr.(^ast.Pointer_Type)
	if is_pointer {
		if pointer.tag != nil do return nil
		base = pointer.elem
	}
	name := plain_name(base)
	original := verifier.records[name]
	if original == nil || !original.failed || original.unsupported_field == "" do return nil
	decl := find_declaration(name)
	if decl == nil do return nil
	structure := decl.derived_expr.(^ast.Struct_Type) or_else nil
	if structure == nil || structure.poly_params != nil || structure.is_raw_union do return nil
	// Every occurrence in code must be a direct field read. In particular
	// the address and the entire parameter may not escape to a callee.
	reads: map[^ast.Ident]string
	for selector in find_all(lit.body, ^ast.Selector_Expr) do if id, found := selector.expr.derived_expr.(^ast.Ident); found && id.name == param do reads[id] = selector.field.name
	if len(reads) == 0 do return nil
	for id in find_all(lit.body, ^ast.Ident) do if id.name == param && id not_in reads do return nil
	if writes_through(lit, param) do return nil
	for op in find_all(lit.body, ^ast.Unary_Expr) do if op.op.kind == .And do for id in find_all(op.expr, ^ast.Ident) do if id.name == param do return nil
	key := fmt.aprintf("#fields.%s", name)
	record := verifier.records[key]
	if record == nil {
		fields: [dynamic]Param
		for member in structure.fields.list {
			if member.type == nil do continue
			t := plain_name(member.type)
			if t == "" do continue
			scalar := basic_type(t)
			if scalar == nil do if enumeration := read_enum(t); enumeration != nil do scalar = type_of_enum(enumeration)
			if scalar == nil do continue
			for ident in member.names do append(&fields, Param{plain_name(ident), scalar})
		}
		append(&fields, Param{"#rest", unknown_type(fmt.aprintf("#rest.%s", name))})
		record = new_clone(Record{name = key, declared_name = name, fields = fields[:], complete = true})
		verifier.records[key] = record
		append(&verifier.records_in_order, record)
	}
	for _, member in reads do if find_field(record, member) < 0 do return nil
	return type_of_pointer(record) if is_pointer else type_of_record(record)
}

read_signature :: proc(theorem: ^Theorem) -> (ok: bool) {
	type := theorem.lit.type
	if type.diverging do return unsupported(theorem.lit.pos, "a diverging procedure")
	outer := verifier.type_names
	verifier.type_names = theorem.type_names
	defer {
		theorem.type_names = verifier.type_names
		verifier.type_names = outer
	}
	read_where(theorem) or_return
	params: [dynamic]Param
	if type.params != nil {
		for field in type.params.list {
			param_type: ^Type
			if field.type != nil {
				// A ^[dynamic]T is like a local dynamic array here. Nobody can give it nil: that needs a variable, and those aren't supported.
				type := field.type
				if pointer, is_pointer := type.derived_expr.(^ast.Pointer_Type); is_pointer && pointer.tag == nil {
					if _, is_dynamic := pointer.elem.derived_expr.(^ast.Dynamic_Array_Type); is_dynamic do type = pointer.elem
				}
				param_type = parameter_type(theorem, type, field) or_return
			}
			else do param_type = type_of_default(field.default_value)
			for field_name in field.names {
				name, type := name_of_identifier(field_name) or_return, param_type
				// The same for a pointer to a struct that is changed here: it is the variable of somebody else, and never nil.
				if type != nil && type.kind == .Pointer && writes_through(theorem.lit, name) {
					type = type_behind(type)
					theorem.changed[name] = true
				}
				append(&params, Param{name, type})
			}
		}
	}
	theorem.params = params[:]
	for clause in theorem.spec.clauses do if says_disjoint(clause) {
		for name in clause.prop.children {
			known := false
			for param in theorem.params do known ||= param.name == name.text && param.type.kind == .Slice
			if !known do return clause_error(name, "'disjoint' is only for the slices in the parameters")
			theorem.disjoint[name.text] = true
		}
	}
	if type.results == nil do return true
	count := 0
	for field in type.results.list do count += max(len(field.names), 1)
	if count > 1 do return read_results(theorem, type.results)
	for field in type.results.list {
		if field.default_value != nil do return unsupported(field.pos, "a default result")
		theorem.has_result = true
		theorem.result.type = read_type(field.type, field.pos) or_return
		if theorem.result.type.kind == .Procedure do return unsupported(field.pos, "returning a procedure")
		if len(field.names) == 1 do theorem.result.name = name_of_identifier(field.names[0]) or_return
		if theorem.result.name == "_" do theorem.result.name = ""
		is_taken := theorem.result.name == ""
		for param in theorem.params do is_taken ||= param.name == "result"
		if !is_taken do for clause in clauses_of(theorem) do name_the_result(clause.prop, theorem.result.name)
	}
	return true
}

name_the_result :: proc(node: ^Ast_Node, name: string) {
	if node == nil || node.type == .Let && node.text == "result" do return
	for child in node.children do if child.type == .Var && child.text == "result" do return
	if node.type == .Ident && node.text == "result" do node.text = name
	for child in node.children do name_the_result(child, name)
}

says_disjoint :: proc(clause: Clause) -> bool {
	return clause.type == .Requires && clause.prop.type == .Func && clause.prop.id == .None && clause.prop.text == "is_disjoint"
}

// What gets smaller, as integers: the first one that isn't the same has to be smaller, and not from below zero.
assume :: proc(state: ^State, fact: Term) { state.path = and(state.path, fact) }

// The program stops if this is false, so the code after it can rely on it. For anything else that would be a mistake.
has_to_hold :: proc(state: ^State, condition: Term, line: int, what: string, has_facts := false) {
	if verifier.defining != nil || verifier.is_quiet do return
	must_be_true(state, condition, line, what, has_facts)
	assume(state, condition)
}

must_be_true :: proc(state: ^State, condition: Term, line: int, what: string, has_facts := false) {
	if verifier.defining != nil || verifier.is_quiet do return
	what := what if verifier.called_from == "" else fmt.tprintf("%s, called by %s", what, verifier.called_from)
	add_checks(state, condition, line, what, slice.clone(state.env[:]), {}, has_facts)
}

add_checks :: proc(state: ^State, condition: Term, line: int, what: string, env: []Binding, result: Value = {}, has_facts := false) {
	locals := slice.clone(state.env[:])
	for part in parts_of(condition) do append(&verifier.checks, Check{
		path = with_witnesses(state.path, part, state.env[:]), condition = part, line = line, what = what, env = env, locals = locals, result = result, abstract = state.abstract, round = state.round, has_facts = has_facts,
	})
}

parts_of :: proc(condition: Term) -> []Term {
	parts: [dynamic]Term
	add :: proc(parts: ^[dynamic]Term, a: Term) {
		if is_operation(a, z3.OP_AND) {
			for part in arguments(a) do add(parts, part)
		} else do append(parts, a)
	}
	add(&parts, condition)
	return parts[:]
}

has_requires :: proc(theorem: ^Theorem) -> bool {
	for clause in theorem.spec.clauses do if clause.type == .Requires && !says_disjoint(clause) do return true
	for param in theorem.params do if has_type_invariant(param.type) do return true
	return false
}
