package main

import "core:fmt"
import "core:odin/ast"
import "core:slice"
import "core:strings"
import "core:time"

/*
What odin-prover says about something that isn't proved. There are only two things that it can know:

	WRONG       a run of the real code has broken a clause, or has stopped, see runs.odin. That is shown with its input.
	NOT PROVED  no run has done that. Then most of the time a clause is missing: about a loop the proof only knows its invariants, and
	            about a procedure that is called only its ensures. It says which ones these are.

What Z3 has as an example is a state that these clauses allow. The code may never get there, so that is only shown with -states.
*/

Calculation :: struct {
	node: ^ast.Node,
	clause: ^Ast_Node,
	line: int,
	fits, unlimited: Term,
}

Running :: struct {
	theorem: ^Theorem,
	type_names: map[string]^Type,
	entry: []Binding,
	jump_targets: [dynamic]^Jump_Target,
	returned: [dynamic]Returned,
	exits: [dynamic]Exit,
	block_depth, inlining: int,
	called_from: string,
}

Execution :: struct {
	using running: Running,
	question: Maybe(Asked),
	was_asked: bool,
	calculating: Calculation,
	only_call: ^ast.Call_Expr, // that may change something inside of an expression
	calculations: [dynamic]Calculation,
	expanding, instances: int,
	deadline: time.Tick,
	is_small, has_explored, asks_for_lemmas, asks_for_ideas, has_tried_ideas, is_proved_with_ideas: bool,
	guesses: []string,
	last_failure: Failure,
	is_quiet: bool,
	collected: Collected_Ideas,
}

Round :: struct {
	line: int,
	env: []Binding,
}

MOST_EXPLAINED :: 3
EXPLAIN_MILLISECONDS :: 2000

// If a run breaks what the procedure promises, or stops the program, then it is wrong whatever the other clauses are.
is_disproved_by :: proc(runs: Runs) -> bool {
	for one in runs.broken do if !one.is_clause || breaks_ensures(one.what) do return true
	return false
}

breaks_ensures :: proc(what: string) -> bool { return strings.has_prefix(what, "the return breaks ") || what == NOT_ALWAYS_TRUE }

NOT_ALWAYS_TRUE :: "what it says isn't always true"

is_broken_in :: proc(runs: Runs, check: Check) -> bool {
	for one in runs.broken do if one.what == check.what || !one.is_clause && one.stopped_line == check.line do return true
	return false
}

report_failures :: proc(states: []Check_State, reported: []int, others: int, work: ^time.Duration) {
	theorem := verifier.theorem
	start := time.tick_now()
	runs := runs_like_examples(theorem, states, try_runs(theorem))
	limits: []string
	if len(runs.broken) == 0 {
		limits = what_overflows(slice.clone(verifier.checks[:]), reported[:min(len(reported), MOST_EXPLAINED)], start, work)
		if slice.any_of_proc(limits, proc(limit: string) -> bool { return limit != "" }) do runs = runs_with(theorem, NEAR_THE_LIMITS, runs)
	}
	work^ += runs.time
	theorem.is_wrong = is_disproved_by(runs)
	// First what is promised, and then where it goes wrong at first, or what else is wrong if nothing that is promised is
	more: [dynamic]string
	most := 2
	for is_promise in ([]bool{true, false}) {
		shown := 0
		for one in runs.broken do if (!one.is_clause || breaks_ensures(one.what)) == is_promise {
			if shown < most do report_run(one)
			else do append(&more, one.what)
			shown += 1
		}
		if shown > 0 do most = 1
	}
	open: [dynamic]int
	for i in reported do if !is_broken_in(runs, verifier.checks[i]) do append(&open, i)
	if theorem.is_wrong {
		for i in open do append(&more, verifier.checks[i].what)
		clear(&open)
	} else if len(runs.broken) > 0 && runs.runs >= MANY_RUNS do log_line("  but %d runs break nothing that the procedure promises, so maybe only this clause is wrong", runs.runs)
	if len(open) > MOST_EXPLAINED {
		for i in open[MOST_EXPLAINED:] do append(&more, verifier.checks[i].what)
		resize(&open, MOST_EXPLAINED)
	}
	if len(open) > 0 do report_open(states, open[:], runs, limits, start, work)
	may_be_endless := false
	for check, i in verifier.checks do may_be_endless ||= check.candidate == 0 && .Proved not_in states[i].flags && strings.has_suffix(check.what, "makes nothing smaller")
	if may_be_endless && !theorem.is_wrong do for one in runs.endless do report_endless(one)
	names: [dynamic]string
	for what in more do add_once(&names, clause_in(what))
	if count := others + len(more); count > 0 {
		log_line("%s: %d more %s of %s %s%s", place(line_of(theorem)), count, "check" if count == 1 else "checks", theorem.name, "isn't proved" if count == 1 else "aren't proved", fmt.tprintf(": %s", some_of(names[:])) if len(names) > 0 else "")
	}
}

// 'ensures ...' out of "the return breaks 'ensures ...'"
clause_in :: proc(what: string) -> string {
	from, to := strings.index_byte(what, '\''), strings.last_index_byte(what, '\'')
	return what[from:to+1] if from >= 0 && to > from else what
}

report_open :: proc(states: []Check_State, open: []int, runs: Runs, limits: []string, start: time.Tick, work: ^time.Duration) {
	theorem := verifier.theorem
	checks := slice.clone(verifier.checks[:])
	limits := limits
	if len(limits) != len(open) do limits = what_overflows(checks, open, start, work)
	for i, at in open {
		check := checks[i]
		log_line("%s: %s in %s: maybe %s", place(check.line), paint("NOT PROVED", .Red), theorem.name, what_of(check))
		log_source_line(check.line)
		switch {
		case runs.runs == 0: log_line("  it couldn't be tried: %s", why_never_run(runs))
		case is_unknown_in(runs, check) != "": log_line("  %d runs of the code can't tell: %s", runs.runs, is_unknown_in(runs, check))
		case check.what == "an iteration makes nothing smaller" || strings.has_suffix(check.what, " makes nothing smaller"):
			log_line("  %s", "see below" if len(runs.endless) > 0 else fmt.tprintf("%d runs terminated. Check the decreases clause and loop invariants", runs.runs))
		case times_seen(runs, check) == 0 && times_seen(runs, check, is_lost = true) > 0: log_line("  %d runs of the code get there, but it is about more than what they can try", min(runs.runs, times_seen(runs, check, is_lost = true)))
		case times_seen(runs, check) == 0: log_line("  none of %d runs of the code gets there", runs.runs)
		case times_seen(runs, check) < 0 && strings.contains(check.what, "'") && !strings.has_prefix(check.what, "an index") && !strings.has_prefix(check.what, "a pointer"): log_line("  the runs of the code don't look at this")
		case runs.runs < 1000 && runs.rejected > 10 * runs.runs: log_line("  only %d of %d inputs satisfy the requires, and with these the code doesn't break it", runs.runs, runs.runs + runs.rejected)
		case: log_line("  no counterexample in %d runs. The proof remains open", min(runs.runs, max(times_seen(runs, check), 1)))
		}
		if limits[at] != "" do log_line("  %s", limits[at])
		else {
			missing := ""
			if time.tick_since(start) < EXPLAIN_MILLISECONDS * time.Millisecond do missing = missing_parts(check, work)
			if missing != "" do log_line("  %s", missing)
			for quantifier, index in verifier.too_large do if contains(revealed(check.condition), quantifier) {
				log_line("  '%s' goes up to '%s', and that could be more than max(int), but it is used as an int. If it never is that large, a requires can say so", index.text, text_of_node(last(index)))
				break
			}
			log_what_is_known(check)
		}
		if options.states && states[i].example != "" do log("  what is known allows this, and maybe the code never gets there:\n%s", states[i].example)
	}
}

// The reason why a run can't say if this holds, or ""
MANY_RUNS :: 1000 // less than that says nothing about what is never broken

is_unknown_in :: proc(runs: Runs, check: Check) -> string {
	whole := fmt.tprintf("%s: ", check.what)
	clause := check.what[:strings.last_index_byte(check.what, '\'')+1]
	for text in runs.unsure do if strings.has_prefix(text, whole) do return text[len(whole):]
	else if len(clause) > 0 && strings.has_prefix(text, clause) do return strings.trim_left(text[len(clause):], ": ")
	return ""
}

// How often a run has looked at this clause, or -1 if it isn't one
times_seen :: proc(runs: Runs, check: Check, is_lost := false) -> int {
	times := -1
	for one in runs.seen do if strings.has_prefix(check.what, one.what) do times = max(times, 0) + (one.lost if is_lost else one.times)
	return times
}

// The proof forgets everything about a loop and about a call that no clause says.
log_what_is_known :: proc(check: Check) {
	theorem := verifier.theorem
	if check.round != nil {
		known: [dynamic]string
		for loop, spec in theorem.loops do for clause in spec.clauses do if clause.type == .Invariant && !clause.is_off && line_of_loop(loop) == check.round.line do append(&known, fmt.aprintf("'%s'", strings.trim_prefix(clause.text, "invariant ")))
		found := 0
		for candidate in verifier.candidates do if candidate.is_used && candidate.line == check.round.line && !candidate.is_measure && candidate.returns == "" {
			found += 1
			if len(known) < 4 do append(&known, fmt.aprintf("'%s'", readable(candidate.text)))
		}
		if len(known) == 0 do log_line("  there is a loop on line %d, and without an invariant the proof knows nothing about what it does", line_in_file(check.round.line))
		else do log_line("  about the loop on line %d the proof only knows %s%s", line_in_file(check.round.line), strings.join(known[:], " and "), " and a few more" if found > 4 else "")
		return
	}
	called: [dynamic]string
	for callee in theorem.calls do if callee != theorem && callee.lemma == nil && !callee.body_is_known do append(&called, name_in_file(callee.name))
	if check.abstract && len(called) > 0 do log_line("  about %s the proof only knows what the ensures says", some_of(called[:]))
	else if has_unused_axioms() do log_line("  the axioms may be needed for it")
	else if check.has_facts do log_line("  it may need a fact that isn't built in, or an assert on the way")
}

line_of_loop :: proc(offset: int) -> int {
	for loop in find_loops(verifier.theorem.lit.body) do if loop.pos.offset == offset do return loop.pos.line
	return 0
}

// For each of them: is it only missing that nothing overflows, or that the numbers aren't that large? That is asked together.
what_overflows :: proc(checks: []Check, open: []int, start: time.Tick, work: ^time.Duration) -> []string {
	texts := make([]string, len(open))
	calculations := make([][]Calculation, len(open))
	for i, at in open do calculations[at] = calculations_in(checks[i:i+1])
	candidates := verifier.candidates
	defer verifier.checks, verifier.candidates = slice.clone_to_dynamic(checks), candidates
	// What is proved for one of the open ones. Everything follows from something that contradicts the requires, so that says nothing.
	suppose :: proc(checks: []Check, open: []int, candidates: []Candidate, condition: Term, work: ^time.Duration) -> []bool {
		verifier.checks, verifier.candidates = slice.clone_to_dynamic(checks), slice.clone_to_dynamic(candidates)
		append(&verifier.checks, Check{path = checks[open[0]].path, condition = false_formula, line = checks[open[0]].line})
		for &check in verifier.checks do check.path = and(check.path, condition)
		states := search_proofs(.Short, work)
		proved := make([]bool, len(open))
		is_impossible := .Proved in states[len(checks)].flags
		for check, i in checks do is_impossible ||= check.is_about_requires && .Proved in states[i].flags
		if !is_impossible do for i, at in open do proved[at] = .Proved in states[i].flags
		return proved
	}
	if len(open) == 0 do return texts
	all_fit := true_formula
	all := calculations_in(checks) // one from inside of a forall is only there with its own variable
	for calculation in all do if !is_open(calculation.fits) do all_fit = and(all_fit, calculation.fits)
	if all_fit != true_formula do for is_proved, at in suppose(checks, open, candidates[:], all_fit, work) do if is_proved && len(calculations[at]) > 0 {
		texts[at] = fmt.aprintf("it is proved if this doesn't overflow: %s", names_of(calculations[at]))
	}
	if len(verifier.calculations) > 0 do for limit in ([]i64{1_000_000_000, 1_000_000, 1000}) {
		if time.tick_since(start) > EXPLAIN_MILLISECONDS * time.Millisecond do break
		text, condition := limited_parameters(limit)
		if text == "" do break
		proved := suppose(checks, open, candidates[:], condition, work)
		if !slice.contains(proved, true) do continue
		for is_proved, at in proved do if is_proved {
			if texts[at] == "" do texts[at] = fmt.aprintf("it is proved if the requires has %s, because then nothing overflows", text)
			else do texts[at] = fmt.aprintf("%s\n  for that it is enough that the requires has %s", texts[at], text)
		}
		break
	}
	return texts
}

missing_parts :: proc(check: Check, work: ^time.Duration) -> string {
	Search :: struct { check: Check, scope: Scope, parts: [dynamic]^Ast_Node }
	add_parts :: proc(search: ^Search, node: ^Ast_Node, path: Term) {
		switch {
		case node.id == .And:
			for part in node.children do add_parts(search, part, path)
			return
		case node.id == .Or && has_and(last(node)): if left, ok := evaluate_node(first(node), &search.scope); ok {
			add_parts(search, last(node), and(path, not(left.ast)))
			return
		}
		case node.type == .If: if condition, ok := evaluate_node(first(node), &search.scope); ok {
			add_parts(search, node.children[1], and(path, condition.ast))
			add_parts(search, last(node), and(path, not(condition.ast)))
			return
		}
		}
		value := evaluate_node(node, &search.scope) or_else {}
		if value.ast == nil do return
		check := search.check
		check.path, check.condition = path, value.ast
		append(&verifier.checks, check)
		append(&search.parts, node)
	}
	has_and :: proc(node: ^Ast_Node) -> bool { for part in nodes_in(node) do if part.id == .And do return true; return false }
	be_quiet()
	for pred in verifier.preds do if pred.recursive && !pred.is_set && pred.declaration != nil && is_app_of(check.condition, pred.open_declaration) {
		search := Search{check = check, scope = {theorem = verifier.theorem}}
		env := make([]Binding, len(pred.params))
		for &binding, i in env do binding = {name = pred.params[i], value = {type = pred.param_types[i], ast = argument(check.condition, i)} if pred.param_types[i].kind != .Procedure else pred.procedures[i]}
		search.scope.env = env
		// Subchecks have their own states. The caller still needs the original
		// checks in exactly the order of its proof results, even on early return.
		original := verifier.checks
		defer verifier.checks = original
		verifier.checks = {}
		add_parts(&search, pred.body, check.path)
		if len(search.parts) < 2 do return ""
		states := make([]Check_State, len(verifier.checks))
		positions := make([]int, len(verifier.checks))
		for &position, i in positions do position = i
		decide(states, positions, .Quick, work)
		missing: [dynamic]string
		for part, i in search.parts do if .Proved not_in states[i].flags do append(&missing, fmt.aprintf("'%s'", words_of_node(part, pred.text)))
		if len(missing) == len(search.parts) do return ""
		return fmt.aprintf("of the pred '%s' this isn't proved: %s, but the rest is", pred.name, strings.join(missing[:], " and "))
	}
	return ""
}

// that every number that the procedure gets, also in a slice, is between -limit and limit, or an empty text if there is none
limited_parameters :: proc(limit: i64) -> (text: string, condition: Term) {
	names: [dynamic]string
	condition = true_formula
	is_limited :: proc(number: Term, limit: i64) -> Term { return and(at_most(int_const(-limit), number), at_most(number, int_const(limit))) }
	for param in verifier.entry do if param.ghost_type == nil do #partial switch param.value.kind {
	case .Int:
		append(&names, param.name)
		condition = and(condition, is_limited(param.value.ast, limit))
	case .Slice: if param.value.type.element.kind == .Int {
		append(&names, fmt.tprintf("the numbers in %s", param.name))
		k := fresh_constant("k", int_sort)
		element := element_at(param.value.ast, k)
		condition = and(condition, for_all({k}, {pattern(element)}, implies(and(at_most(int_const(0), k), less(k, param.value.len)), is_limited(element, limit))))
	}
	}
	if len(names) > 0 do text = fmt.tprintf("%s between %d and %d", strings.join(names[:], ", "), -limit, limit)
	return
}

is_too_late :: proc() -> bool { return verifier.deadline != {} && time.tick_since(verifier.deadline) > 0 }

calculations_in :: proc(checks: []Check) -> []Calculation {
	seen: map[Term]bool
	for check in checks do for formula in ([2]Term{check.path, check.condition}) do for part in subterms(revealed(formula)) do seen[part] = true
	found: [dynamic]Calculation
	for calculation in verifier.calculations do if seen[calculation.unlimited] do append(&found, calculation)
	return found[:]
}

name_of :: proc(calculation: Calculation) -> string {
	return fmt.tprintf("%s on line %d", quoted(calculation.node) if calculation.node != nil else fmt.tprintf("'%s' in the clause", text_of_new_node(calculation.clause)), line_in_file(calculation.line))
}

names_of :: proc(calculations: []Calculation) -> string {
	names: [dynamic]string
	for calculation in calculations do if name := name_of(calculation); !slice.contains(names[:], name) do append(&names, name)
	return strings.join(names[:], ", ")
}
