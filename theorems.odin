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
	written_in: ^Source_File, // the proof file with its clauses, or nil if they are with the code
	using signature: Signature,
	using written: Written,
	using progress: Progress,
	using used_in_clauses: Used_In_Clauses,
}

Signature :: struct {
	params: []Param,
	result: Param,
	results: []Param,
	initial: map[string]^ast.Expr, // of the results that don't start as zero
	type_names: map[string]^Type,
	has_result, has_names, supported: bool,
	has_utf16: bool,
}

Written :: struct {
	spec: Spec,
	loops: map[int]Spec,
	ghosts: [dynamic]Ghost,
	constants: map[string]^ast.Expr,
	changed: map[string]bool,
	resized: map[string]bool, // the ones of them that are a ^[dynamic]T and may get another length
	disjoint: map[[2]string]bool, // a separate requires for each group, never transitive
	length_only, changed_ghosts: map[string]bool,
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
	for_all: map[^Theorem]bool, // the lemmas in a 'use forall x :: lemma(x)'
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
	budget_hit, interrupted: bool,
	is_ieee: bool, // see ieee.odin
	with_numbers: ^Theorem_Result, // what came out before it was tried with the bits
	is_wrong, is_reliable, may_not_end, has_floats, is_up_to_callers, has_bits, is_second_try, has_failed, was_explored, was_run: bool,
	unseen: int, // how many clauses no run says anything about, with -test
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
	goal: Goal,
	env: []Binding,
	locals: []Binding, // like env, but also at a return, where env only has what the caller knows
	result: Value,
	round: ^Round,
	candidate: int,
	way: int, // in verifier.inductions
	abstract, has_facts: bool,
	is_guidance: bool, // see defined.odin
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
	other_names: map[^ast.Proc_Lit][]Other_Name,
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
	must_be_true(&state, false_formula, line_of(theorem), {kind = .Axioms})
	return true
}

// Everything is assumed that smaller parameters would make true, if there is a decreases.
execute_lemma :: proc() -> bool {
	theorem, lemma := verifier.theorem, verifier.theorem.lemma
	verifier.inductions, verifier.ways, verifier.clause_uses = nil, nil, {}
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
	verifier.is_claimed = true
	required: [dynamic]Clause
	if says.id == .Implies {
		append(&required, Clause{type = .Requires, prop = first(says), line = first(says).line})
		verifier.clause_has_facts = false
		verifier.is_required = true
		requires := evaluate_node(says.children[0], &scope) or_return
		verifier.is_required = false
		if requires.kind != .Bool do return clause_error(says.children[0], "a lemma has to be a proposition")
		note_lemma(first(says), scope, state)
		assume(&state, requires.ast)
		facts = verifier.clause_has_facts
		says = last(says)
	}
	if !lemma.is_real do begin_with_floats(state.env[:], required[:], &scope, line_of(theorem))
	if theorem.has_floats do scope.known = state.path
	for clause in lemma.hints do if !clause.is_off {
		condition := evaluate_clause(clause, &scope, is_claimed = clause.type == .Assert) or_return
		if clause.type == .Assert do must_be_true(&state, condition, clause.prop.line, {kind = .Assert, clause = clause.text}, facts || verifier.clause_has_facts)
		assume(&state, condition)
	}
	note_lemma(says, scope, state)
	for node in conjuncts_of_node(says) {
		verifier.clause_has_facts, verifier.is_claimed = false, true
		value, is_right := evaluate_node(node, &scope)
		if is_right && value.kind != .Bool do is_right = clause_error(node, "a lemma has to be a proposition")
		if !is_right do return not_verified(line_of(theorem), "some of what it says is broken")
		must_be_true(&state, value.ast, node.line, {kind = .Lemma}, facts || verifier.clause_has_facts)
	}
	finish_facts()
	theorem.state = .Not_Proved
	return true
}

// Does everything in it fit where a number of the code meets one without a limit? See defined.odin.
note_lemma :: proc(says: ^Ast_Node, scope: Scope, state: State) {
	scope := scope
	scope.known = state.path
	note_use(.Ensures, slice.clone([]Clause{{type = .Ensures, prop = says, text = text_of_node(says), line = says.line}}), scope, says.line)
}

execute_procedure :: proc() -> bool {
	theorem := verifier.theorem
	if theorem.is_outdated do return not_verified(line_of(theorem), "its code has changed since its clauses were written, see above")
	if theorem.spec.broken do return not_verified(line_of(theorem), "some of its clauses are broken")
	if !theorem.supported do return false
	// A trusted contract still has to load. Its body is not verified.
	if theorem.trusted {
		theorem.state = .Not_Proved
		return true
	}
	// A standalone slice is modeled as a separate array. It may also
	// expose cells of a node's child slice, even through a second view.
	for c in verifier.heap_columns do if c.field == "#cells" && (theorem.changed_ghosts[c.name] || len(theorem.changed) != 0) {
		for param in theorem.params {
			t := param.type
			if t.kind == .Slice && may_overlap(t.element, c.type.element) || t.record != nil && t.record.borrows_slices {
				return unsupported(theorem.lit.pos, "a slice in '%s' may overlap a writable heap slice", param.name)
			}
		}
	}
	// A read-only view is a snapshot. A write through a different
	// parameter could invalidate the backing array, even across a call.
	if len(theorem.changed) != 0 do for param in theorem.params {
		if param.type.record == nil || !param.type.record.borrows_slices do continue
		for field in param.type.record.fields do if field.type.kind == .Slice {
			return unsupported(theorem.lit.pos, "reading slice '%s.%s' while another parameter may write its backing array", param.name, field.name)
		}
	}
	verifier.type_names = theorem.type_names
	start := State{path = true_formula}
	for param, i in theorem.params {
		append(&start.env, Binding{name = param.name, value = fresh_real(&start, param.name, param.type), is_of_caller = is_of_caller(theorem, i)})
		for other in theorem.params[:i] {
			if param.type.kind != .Slice || other.type.kind != .Slice do continue
			if theorem.disjoint[{param.name, other.name}] || !needs_separation(theorem, param.name, other.name) do continue
			if !may_overlap(param.type.element, other.type.element) do continue
			written, second := param.name, other.name
			if !theorem.changed[written] do written, second = second, written
			return unsupported(theorem.lit.pos, "writing '%s', which may overlap '%s', without 'requires is_disjoint(%s, %s)'", written, second, written, second)
		}
	}
	for param, i in theorem.params do if known := known_constant(theorem, param); known != nil do start.env[i].value.ast = known
	ghosts := fresh_ghosts(&start)
	verifier.entry = with_ghosts(start.env[:], ghosts)
	append_named_results(&start, theorem)
	append(&start.env, ..ghosts)
	nensures := 0
	verifier.clause_uses = {}
	scope := Scope{theorem = theorem, env = verifier.entry, old = verifier.entry}
	of_types := start.path
	for clause in theorem.spec.clauses do if !clause.is_off {
		switch clause.type {
		case .Trusted:
		case .Decreases:
			if verifier.measure != nil do return not_verified(line_of(theorem), "there can only be one decreases")
			verifier.measure = evaluate_measure(clause.prop, &scope) or_return
		case .Requires:
			if says_disjoint(clause) do continue
			assume(&start, evaluate_clause(clause, &scope, is_claimed = true) or_return)
			verifier.requires_facts ||= verifier.clause_has_facts
		case .Ensures: nensures += 1
		case .Modifies:
			nensures += 1
			if verifier.has_regions do continue
			verifier.has_regions = true
			verifier.regions = regions_of(theorem, &scope) or_return
		case .Invariant: return not_verified(line_of(theorem), "an invariant belongs to a loop")
		case .Where:
		case .Assert, .Use, .Label, .Ghost, .Witness: return not_verified(line_of(theorem), "assert, use, label and ghost belong into the procedure")
		}
	}
	begin_with_floats(verifier.entry, theorem.spec.clauses[:], &scope, line_of(theorem))
	in_requires := scope
	in_requires.known = of_types
	note_use(.Requires, theorem.spec.clauses[:], in_requires, line_of(theorem))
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
	return not_verified_as(.Unsupported, pos.line, "%s isn't supported", fmt.tprintf(what, ..args) if len(args) > 0 else what)
}

quoted :: proc(node: ^ast.Node) -> string {
	code := code_of(node)
	line := strings.trim_space(code[:strings.index_byte(code, '\n')] if strings.contains(code, "\n") else code)
	return fmt.tprintf("'%s'", line)
}

// A read-only parameter can expose fields without modelling the entire
// record. A borrowed slice carries both elements and length. Use a distinct
// datatype with an opaque remainder, so matching visible fields never
// implies equality of the original structs. No constructor has this type.
parameter_type :: proc(theorem: ^Theorem, expr: ^ast.Expr, field: ^ast.Field) -> (type: ^Type, ok: bool) {
	if plain_name(expr) == "string16" && theorem.lit.body != nil && !theorem.trusted {
		for ident in field.names do if !reads_code_units(theorem, plain_name(ident)) {
			return nil, unsupported(field.pos, "using a string16 parameter except for len and indexed reads")
		}
		theorem.has_utf16 = true
		return unique_type({kind = .Slice, element = type_of_sized(16)}), true
	}
	if theorem.trusted || theorem.lit.body == nil || len(field.names) != 1 ||
	   !theorem.is_marked && len(theorem.spec.clauses) == 0 { return read_type(expr, field.pos) }
	quiet := verifier.is_quiet
	verifier.is_quiet = true
	type, ok = read_type(expr, field.pos)
	verifier.is_quiet = quiet
	if ok do return
	param := plain_name(field.names[0])
	blocked: string
	if view := read_only_view(theorem, expr, param, &blocked); view != nil do return view, true
	if blocked != "" do return nil, unsupported(field.pos, "writing through or retaining read-only slice '%s.%s'", param, blocked)
	return read_type(expr, field.pos)
}

// Odin indexes string16 in UTF-16 code units. Only these observations
// coincide with a slice of u16. In particular a range may decode runes.
reads_code_units :: proc(theorem: ^Theorem, name: string) -> bool {
	body := theorem.lit.body
	allowed: map[^ast.Expr]bool
	for index in find_all(body, ^ast.Index_Expr) do allowed[strip_parens(index.expr)] = true
	for call in find_all(body, ^ast.Call_Expr) do if len(call.args) == 1 && built_in_called(call) == "len" && !is_declared_in(theorem, "len") {
		allowed[strip_parens(call.args[0])] = true
	}
	for assign in find_all(body, ^ast.Assign_Stmt) do for lhs in assign.lhs {
		if part, indexed := strip_parens(lhs).derived_expr.(^ast.Index_Expr); indexed && plain_name(strip_parens(part.expr)) == name do return false
	}
	for id in find_all(body, ^ast.Ident) do if id.name == name && !allowed[id] do return false
	return true
}

read_only_view :: proc(theorem: ^Theorem, expr: ^ast.Expr, param: string, blocked: ^string) -> ^Type {
	lit := theorem.lit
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
	if structure == nil || structure.fields == nil do return nil
	// An embedded record gets the same one-hop view as a direct
	// parameter, so a read-only predicate can consume it.
	depth := 1 if is_pointer else 2
	for member in structure.fields.list do if .Using in member.flags do depth = 2
	// A slice that never appears in code or a clause stays opaque. In
	// particular a scalar metadata read needs no separation from a write.
	with_slices := reads_slice_field(theorem, param, structure)
	record := read_view(name, depth, with_slices)
	if record == nil do return nil
	// A view has no pointer identity or writable aliases. A pointer
	// can only be tested against nil or used for another field read.
	reads: map[^ast.Ident]bool
	owners: map[^ast.Selector_Expr]bool
	// Borrow only for an immediate read or a directly returned subslice.
	// Calls cannot consume borrowed returns as newly owned storage.
	borrowed: map[^ast.Selector_Expr]bool
	for ret in find_all(lit.body, ^ast.Return_Stmt) do if len(ret.results) == 1 {
		part := strip_parens(ret.results[0]).derived_expr.(^ast.Slice_Expr) or_continue
		if field, ok := strip_parens(part.expr).derived_expr.(^ast.Selector_Expr); ok do borrowed[field] = true
	}
	for index in find_all(lit.body, ^ast.Index_Expr) {
		if field, ok := strip_parens(index.expr).derived_expr.(^ast.Selector_Expr); ok do borrowed[field] = true
	}
	for loop in find_all(lit.body, ^ast.Range_Stmt) {
		if field, ok := strip_parens(loop.expr).derived_expr.(^ast.Selector_Expr); ok do borrowed[field] = true
	}
	for call in find_all(lit.body, ^ast.Call_Expr) {
		// Procedures used in clauses are checked for purity. The argument
		// must still match the callee's view when the call is evaluated.
		target := plain_name(call.expr)
		if callee := find_procedure(target); !with_slices && callee != nil && callee.in_clauses && !callee.trusted && !is_declared_in(theorem, target) {
			for arg in call.args {
				if id, ok := strip_parens(arg).derived_expr.(^ast.Ident); ok && id.name == param do reads[id] = true
				if field, ok := strip_parens(arg).derived_expr.(^ast.Selector_Expr); ok do owners[field] = true
			}
		}
		if built_in_called(call) == "len" && len(call.args) == 1 && !is_declared_in(theorem, "len") {
			if field, ok := strip_parens(call.args[0]).derived_expr.(^ast.Selector_Expr); ok do borrowed[field] = true
		}
	}
	writes := writes_through(lit, param)
	selectors := find_all(lit.body, ^ast.Selector_Expr)
	for selector in selectors {
		if owner, ok := strip_parens(selector.expr).derived_expr.(^ast.Selector_Expr); ok do owners[owner] = true
	}
	for comparison in find_all(lit.body, ^ast.Binary_Expr) {
		if comparison.op.kind != .Cmp_Eq && comparison.op.kind != .Not_Eq do continue
		one, other := strip_parens(comparison.left), strip_parens(comparison.right)
		if plain_name(one) == "nil" do one, other = other, one
		if plain_name(other) != "nil" do continue
		if id, ok := one.derived_expr.(^ast.Ident); ok && is_pointer && id.name == param do reads[id] = true
		if selector, ok := one.derived_expr.(^ast.Selector_Expr); ok do owners[selector] = true
	}
	for selector in selectors {
		id, found := strip_parens(selector.expr).derived_expr.(^ast.Ident)
		if !found || id.name != param do continue
		i := find_field(record, selector.field.name)
		if i < 0 {
			if promoted_by(record, selector.field.name) < 0 {
				if !borrowed[selector] || !has_view_length(record, selector.field.name) do return nil
			}
		} else if record.fields[i].type.kind == .Pointer && !owners[selector] do return nil
		if i >= 0 && record.fields[i].type.kind == .Slice && (!borrowed[selector] || writes) {
			blocked^ = selector.field.name
			return nil
		}
		reads[id] = true
	}
	if len(reads) == 0 do return nil
	// A field with the parameter's name, as in name.name, is not
	// another reference to the parameter.
	for selector in selectors do reads[selector.field] = true
	for id in find_all(lit.body, ^ast.Ident) do if id.name == param && id not_in reads do return nil
	if writes do return nil
	for op in find_all(lit.body, ^ast.Unary_Expr) do if op.op.kind == .And do for id in find_all(op.expr, ^ast.Ident) do if id.name == param do return nil
	return type_of_pointer(record) if is_pointer else type_of_record(record)
}

// Only the elements and length are observable through a borrowed view.
view_slice_element :: proc(expr: ^ast.Expr) -> ^ast.Expr {
	if expr == nil do return nil
	#partial switch t in expr.derived_expr {
	case ^ast.Array_Type: if t.len == nil && t.tag == nil do return t.elem
	case ^ast.Dynamic_Array_Type: if t.tag == nil do return t.elem
	}
	return nil
}

reads_slice_field :: proc(theorem: ^Theorem, param: string, structure: ^ast.Struct_Type) -> bool {
	fields: map[string]bool
	for member in structure.fields.list {
		if view_slice_element(member.type) != nil do for id in member.names do fields[plain_name(id)] = true
	}
	if len(fields) == 0 do return false
	for selector in find_all(theorem.lit.body, ^ast.Selector_Expr) {
		if plain_name(strip_parens(selector.expr)) == param && fields[selector.field.name] do return true
	}
	mentions :: proc(node: ^Ast_Node, param: string, fields: map[string]bool) -> bool {
		if node == nil do return false
		if node.type == .Field && fields[node.text] && first(node).type == .Ident && first(node).text == param do return true
		for child in node.children do if mentions(child, param, fields) do return true
		return false
	}
	for clause in clauses_of(theorem) do if mentions(clause.prop, param, fields) do return true
	return false
}

// Keep the real owning field of a promoted selector. In particular,
// reading v.kind through "using type: ^Type" must still check v.type.
read_view :: proc(name: string, depth: int, with_slices := false) -> ^Record {
	if name == "" do return nil
	key := fmt.aprintf("#fields%d%s.%s", depth, "+slices" if with_slices else "", name)
	if existing := verifier.records[key]; existing != nil do return existing
	decl := find_declaration(name)
	if decl == nil do return nil
	structure := decl.derived_expr.(^ast.Struct_Type) or_else nil
	if structure == nil || structure.poly_params != nil || structure.is_raw_union do return nil
	fields: [dynamic]Param
	promotions: map[string]int
	for member in structure.fields.list {
		if member.type == nil do continue
		t := plain_name(member.type)
		field_type := basic_type(t)
		if field_type == nil do if enumeration := read_enum(t); enumeration != nil do field_type = type_of_enum(enumeration)
		if with_slices do if element := view_slice_element(member.type); element != nil {
			// A record element must load completely and cannot itself have
			// pointers or views. This keeps the borrowed elements immutable.
			if elem := type_named(plain_name(element)); elem != nil && (elem.kind in (bit_set[Kind]{.Int, .Sized, .Bool, .Real, .Enum, .String}) ||
			   elem.kind == .Record && elem.record.complete && !elem.record.is_map && !has_inside(elem, {.Pointer, .Slice, .Union, .Map})) {
				field_type = unique_type({kind = .Slice, element = elem})
			}
		}
		if field_type == nil && depth > 0 {
			// Each hop consumes a level, including ordinary by-value fields.
			// Recursive pointers therefore end at a scalar-only view.
			if ptr, ok := member.type.derived_expr.(^ast.Pointer_Type); ok && ptr.tag == nil {
				if child := read_view(plain_name(ptr.elem), depth-1); child != nil do field_type = type_of_pointer(child)
			} else if t != "" {
				if child := read_view(t, depth-1); child != nil do field_type = type_of_record(child)
			}
		}
		if field_type == nil {
			// A slice header has a length even if its elements contain
			// pointers or opaque types. Expose no element getter here.
			if view_slice_element(member.type) != nil do for ident in member.names {
				append(&fields, Param{length_name(plain_name(ident)), type_int})
			}
			continue
		}
		for ident in member.names {
			if .Using in member.flags && (field_type.kind == .Pointer || field_type.kind == .Record) {
				for child in field_type.record.fields {
					promotions[child.name] = -1 if child.name in promotions else len(fields)
				}
			}
			append(&fields, Param{plain_name(ident), field_type})
		}
	}
	// A direct declaration shadows a promoted name even if it is opaque.
	for member in structure.fields.list do for ident in member.names {
		delete_key(&promotions, plain_name(ident))
		delete_key(&promotions, length_name(plain_name(ident)))
	}
	append(&fields, Param{"#rest", unknown_type(fmt.aprintf("#rest.%s", name))})
	if with_slices do for field in fields[:] do if field.type.kind == .Slice do append(&fields, Param{length_name(field.name), type_int})
	view := new_clone(Record{name = key, declared_name = name, borrows_slices = with_slices, fields = fields[:], promotions = promotions, complete = true})
	verifier.records[key] = view
	append(&verifier.records_in_order, view)
	return view
}

has_view_length :: proc(record: ^Record, field: string) -> bool {
	if record == nil || record.declared_name == "" || record.has_results do return false
	key := length_name(field)
	return find_field(record, key) >= 0 || promoted_by(record, key) >= 0
}

promoted_by :: proc(record: ^Record, name: string) -> int {
	owner, found := record.promotions[name]
	return owner if found else -1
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
				if type != nil && type.kind == .Pointer && !heap_pointer(type) && writes_through(theorem.lit, name) {
					type = type_behind(type)
					theorem.changed[name] = true
				}
				append(&params, Param{name, type})
			}
		}
	}
	theorem.params = params[:]
	for clause in theorem.spec.clauses do if says_disjoint(clause) {
		for name, i in clause.prop.children {
			known := false
			for param in theorem.params do known ||= param.name == name.text && param.type.kind == .Slice
			if !known do return clause_error(name, "'disjoint' is only for the slices in the parameters")
			for other in clause.prop.children[:i] {
				if other.text == name.text do return clause_error(name, "the same slice appears twice in 'is_disjoint'")
				theorem.disjoint[{name.text, other.text}] = true
				theorem.disjoint[{other.text, name.text}] = true
			}
		}
	}
	if type.results == nil do return true
	count := 0
	for field in type.results.list do count += max(len(field.names), 1)
	if count > 1 do return read_results(theorem, type.results)
	for field in type.results.list {
		theorem.has_result = true
		theorem.result.type = type_of_result(field) or_return
		if theorem.result.type.kind == .Procedure do return unsupported(field.pos, "returning a procedure")
		read_initial(theorem, field, theorem.result.type) or_return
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
	must_be_true(state, condition, line, step(what), has_facts)
	assume(state, condition)
}

must_be_true :: proc(state: ^State, condition: Term, line: int, goal: Goal, has_facts := false) {
	if verifier.defining != nil || verifier.is_quiet do return
	goal := goal
	goal.called_from = verifier.called_from
	add_checks(state, condition, line, goal, slice.clone(state.env[:]), {}, has_facts)
}

add_checks :: proc(state: ^State, condition: Term, line: int, goal: Goal, env: []Binding, result: Value = {}, has_facts := false) {
	locals := slice.clone(state.env[:])
	for part in parts_of(condition) do append(&verifier.checks, Check{
		path = with_witnesses(state.path, part, state.env[:]), condition = part, line = line, goal = goal, env = env, locals = locals, result = result, abstract = state.abstract, round = state.round, has_facts = has_facts,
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
