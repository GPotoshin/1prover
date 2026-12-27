package main

import "core:fmt"
import "core:odin/ast"
import "core:odin/tokenizer"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:time"

/*
What else can be asked when the proofs are done. Each job has its own copy of everything that was loaded, so it can change a statement or
the random numbers and nobody else sees that.

	-mutate        makes small mistakes in the code, one at a time. If everything is still proved then the clauses say too little
	-assumptions   leaves out parts of the requires. What nobody needs only makes the procedure less useful
	-stable:N      proves everything N times with other random numbers
	-ask:"9: x>0"  is that always true at the start of line 9?
*/

Mistake :: struct {
	node: ^ast.Node,
	op: tokenizer.Token_Kind,
	text: string,
	at, line: int,
	what: string,
}

mistakes_in :: proc(theorem: ^Theorem) -> []Mistake {
	found: [dynamic]Mistake
	leave_out :: proc(found: ^[dynamic]Mistake, node: ^ast.Node, stmts: []^ast.Stmt) {
		for stmt, i in stmts do #partial switch s in stmt.derived_stmt {
		case ^ast.Assign_Stmt, ^ast.Expr_Stmt, ^ast.Branch_Stmt:
			append(found, Mistake{node = node, at = i, line = stmt.pos.line, what = fmt.aprintf("without '%s'", first_line_of(code_of(stmt)))})
		}
	}
	for node in nodes_in(theorem.lit.body) do #partial switch n in node.derived {
	case ^ast.Block_Stmt: leave_out(&found, node, n.stmts)
	case ^ast.Case_Clause: leave_out(&found, node, n.body)
	case ^ast.Basic_Lit:
		if number, ok := strconv.parse_i64(n.tok.text); ok && n.tok.kind == .Integer {
			text := fmt.aprint(number + 1)
			append(&found, Mistake{node = node, text = text, line = node.pos.line, what = fmt.aprintf("with %s instead of %s", text, n.tok.text)})
		}
	case ^ast.Binary_Expr:
		op: tokenizer.Token_Kind
		#partial switch n.op.kind {
		case .Lt:      op = .Lt_Eq
		case .Lt_Eq:   op = .Lt
		case .Gt:      op = .Gt_Eq
		case .Gt_Eq:   op = .Gt
		case .Cmp_Eq:  op = .Not_Eq
		case .Not_Eq:  op = .Cmp_Eq
		case .Add:     op = .Sub
		case .Sub:     op = .Add
		case .Mul:     op = .Add
		case .Quo:     op = .Mul
		case .Cmp_And: op = .Cmp_Or
		case .Cmp_Or:  op = .Cmp_And
		case .And:     op = .Or
		case .Or:      op = .And
		case .Shl:     op = .Shr
		case .Shr:     op = .Shl
		case: continue
		}
		text := tokenizer.tokens[op]
		append(&found, Mistake{node = node, op = op, text = text, line = n.op.pos.line, what = fmt.aprintf("with '%s' instead of '%s' in '%s'", text, n.op.text, first_line_of(code_of(node)))})
	}
	return found[:]
}

make_mistake :: proc(mistake: Mistake) {
	without :: proc(stmts: []^ast.Stmt, i: int) -> []^ast.Stmt { return slice.concatenate([][]^ast.Stmt{stmts[:i], stmts[i+1:]}) }
	#partial switch n in mistake.node.derived {
	case ^ast.Block_Stmt:  n.stmts = without(n.stmts, mistake.at)
	case ^ast.Case_Clause: n.body = without(n.body, mistake.at)
	case ^ast.Basic_Lit:   n.tok.text = mistake.text
	case ^ast.Binary_Expr: n.op.kind, n.op.text = mistake.op, mistake.text
	}
}

first_line_of :: proc(text: string) -> string {
	end := strings.index_byte(text, '\n')
	return text if end < 0 else fmt.tprintf("%s ...", strings.trim_space(text[:end]))
}

find_weak_clauses :: proc(at_once: int) {
	@(static) made, noticed, slow: int
	jobs: [dynamic]Theorem_Job
	for pkg in packages do for theorem in pkg.verifier.all {
		// What clauses say with a procedure like is_end() changes together with it if nothing else says what that returns.
		says_nothing := true
		for clause in theorem.spec.clauses do says_nothing &&= clause.type != .Ensures
		if !is_worth_a_try(theorem) || theorem.lemma != nil || theorem.in_clauses && says_nothing do continue
		append(&jobs, quick_job(theorem))
	}
	nprocedures := len(jobs)
	begin_entry()
	run_theorem_jobs(&jobs, at_once, proc(jobs: ^[dynamic]Theorem_Job, job: Theorem_Job) {
		if mistake, is_one := job.mistake.?; is_one {
			made += 1
			if !is_proved_as_before(job) do noticed += 1
			else do log_line("%s: %s in %s: everything is still proved %s", place(mistake.line), paint("NOT NOTICED", .Yellow), job.theorem.name, mistake.what)
			return
		}
		if is_too_slow(job, &slow) do return
		for mistake in mistakes_in(job.theorem) {
			next := quick_job(job.theorem)
			next.mistake = mistake
			append(jobs, next)
		}
	})
	log_line("%d small mistakes in %d procedures: the proofs notice %d of them", made, nprocedures - slow, noticed)
	if made > noticed do log_line("for the others either the clauses say too little, or it makes no difference")
}

is_too_slow :: proc(job: Theorem_Job, count: ^int) -> bool {
	if is_proved_as_before(job) do return false
	count^ += 1
	log_line("%s: %s needs longer than a short attempt, so nothing was tried with it", place(line_of(job.theorem)), job.theorem.name)
	return true
}

assumptions_in :: proc(theorem: ^Theorem) -> []^Ast_Node {
	add :: proc(found: ^[dynamic]^Ast_Node, node: ^Ast_Node) {
		switch {
		case node.id == .And: for child in node.children do add(found, child)
		case node.id == .Implies || node.type == .Forall: add(found, last(node))
		case: append(found, node)
		}
	}
	found: [dynamic]^Ast_Node
	if theorem.lemma == nil do for clause in theorem.spec.clauses {
		if clause.type == .Requires && !says_disjoint(clause) do add(&found, clause.prop)
	} else if theorem.lemma.body.id == .Implies do add(&found, theorem.lemma.body.children[0])
	return found[:]
}

find_needless_assumptions :: proc(at_once: int) {
	@(static) tried, needless, slow: int
	jobs: [dynamic]Theorem_Job
	for pkg in packages do for theorem in pkg.verifier.all do if is_worth_a_try(theorem) && len(assumptions_in(theorem)) > 0 do append(&jobs, quick_job(theorem))
	begin_entry()
	run_theorem_jobs(&jobs, at_once, proc(jobs: ^[dynamic]Theorem_Job, job: Theorem_Job) {
		if len(job.unassumed) == 0 && is_too_slow(job, &slow) do return
		is_same := is_proved_as_before(job)
		next := quick_job(job.theorem)
		part: ^Ast_Node
		part, next.unassumed = leave_out(assumptions_in(job.theorem), job.unassumed, is_same)
		if part != nil do tried += 1
		if part != nil && is_same {
			needless += 1
			verifier = &job.owner.verifier
			verifier.theorem = job.theorem
			log_line("%s: %s in %s: it is proved without %s", place(part.line), paint("NOT NEEDED", .Yellow), job.theorem.name, text_of_assumption(job.theorem, part))
		}
		if next.unassumed != nil do append(jobs, next)
	})
	log_line("%d parts of requires were left out: %d of them aren't needed", tried, needless)
}

text_of_assumption :: proc(theorem: ^Theorem, part: ^Ast_Node) -> string {
	words := words_of_node(part, theorem.lemma.text) if theorem.lemma != nil else ""
	for clause in theorem.spec.clauses do if words == "" {
		words = words_of_node(part, clause.source)
		if !strings.contains(clause.text, words) do words = ""
	}
	if words != "" do return fmt.tprintf("'%s'", words)
	return fmt.tprintf("the part with '%s' at position %d of its requires", part.text, part.pos)
}

is_worth_a_try :: proc(theorem: ^Theorem) -> bool {
	verifier = &theorem.owner.verifier
	return is_proved(theorem) && !theorem.trusted && !theorem.is_discovered && !theorem.is_about_axioms && is_chosen(theorem.name) && source_of(line_of(theorem)).is_asked
}

Times :: struct {
	theorem: ^Theorem,
	proved, tried: int,
	fastest, slowest: time.Duration,
}

find_unstable_proofs :: proc(at_once: int) {
	@(static) times: map[^Theorem]Times
	jobs: [dynamic]Theorem_Job
	for seed in 1..=options.stable do for pkg in packages do for theorem in pkg.verifier.all do if is_worth_a_try(theorem) {
		append(&jobs, Theorem_Job{owner = pkg, theorem = theorem, kind = .Whole, seed = seed})
	}
	begin_entry()
	run_theorem_jobs(&jobs, at_once, proc(jobs: ^[dynamic]Theorem_Job, job: Theorem_Job) {
		one := times[job.theorem] or_else Times{theorem = job.theorem, fastest = max(time.Duration)}
		one.tried += 1
		one.proved += int(job.result.state == .Proved || job.result.state == .Postponed)
		one.fastest, one.slowest = min(one.fastest, job.result.time), max(one.slowest, job.result.time)
		times[job.theorem] = one
	})
	MOST_TIMES_SLOWER :: 5
	WORTH_A_LINE :: 500 * time.Millisecond
	count := 0
	for pkg in packages do for theorem in pkg.verifier.all do if one, is_there := times[theorem]; is_there {
		verifier = &pkg.verifier
		is_slow := one.slowest > WORTH_A_LINE && one.slowest > MOST_TIMES_SLOWER * one.fastest
		if one.proved == one.tried && !is_slow do continue
		count += 1
		what := fmt.tprintf("%d of %d times proved", one.proved, one.tried) if one.proved < one.tried else "always proved"
		log_line("%s: %s in %s: %s, in %s to %s", place(line_of(theorem)), paint("UNSTABLE", .Yellow), theorem.name, what, show_time(one.fastest), show_time(one.slowest))
	}
	log_line("%d of %d proofs are stable, tried with %d seeds each", len(times) - count, len(times), options.stable)
}

Asked :: struct {
	text: string,
	line, offset: int,
}

ASKED :: "isn't always true there"

answer_question :: proc(at_once: int) {
	for entry in log_entries do entry.is_finished = true
	begin_entry()
	colon := strings.index_byte(options.ask, ':')
	line, is_number := strconv.parse_int(strings.trim_space(options.ask[:max(colon, 0)]))
	if !is_number {
		log_line("a question is a line and what could be true at its start, like -ask:\"12: x > 0\"")
		statistics.broken += 1
		return
	}
	for pkg in packages do for theorem in pkg.verifier.all {
		verifier = &pkg.verifier
		if theorem.lemma != nil || !source_of(line_of(theorem)).is_asked || !theorem.supported || theorem.lit.body == nil do continue
		line := source_of(line_of(theorem)).first_line + line - 1
		if line <= theorem.lit.body.pos.line || line > theorem.lit.body.end.line do continue
		offset := 0
		for _ in 1..<line do offset += strings.index_byte(verifier.file.src[offset:], '\n') + 1
		jobs: [dynamic]Theorem_Job
		append(&jobs, Theorem_Job{owner = pkg, theorem = theorem, kind = .Whole, question = Asked{strings.trim_space(options.ask[colon+1:]), line, offset}})
		run_theorem_jobs(&jobs, at_once, proc(jobs: ^[dynamic]Theorem_Job, job: Theorem_Job) {
			question := job.question.?
			log("%s", job.result.log)
			if job.result.state == .Proved do log_line("%s: %s, '%s' is always true at the start of that line", place(question.line), paint("YES", .Green), question.text)
			else do statistics.broken += 1
		})
		return
	}
	log_line("%s:%d: there is no procedure with this line", options.file_name, line)
	statistics.broken += 1
}

ask_here :: proc(question: Asked, state: ^State) -> (ok: bool) {
	node := clause_from(state, question.line, question.text)
	if node == nil do return not_verified(question.line, "'%s' can't be read as a clause", question.text)
	scope := scope_of(state)
	condition := evaluate_node(node, &scope) or_return
	if condition.kind != .Bool do return not_verified(question.line, "'%s' isn't something that can be true or false", question.text)
	verifier.was_asked = true
	must_be_true(state, condition.ast, question.line, fmt.tprintf("'%s' %s", question.text, ASKED))
	return true
}

only_asked_checks :: proc() {
	kept: [dynamic]Check
	for check in verifier.checks do if check.candidate > 0 || strings.contains(check.what, ASKED) do append(&kept, check)
	verifier.checks = kept
}
