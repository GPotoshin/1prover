package main

import "core:hash"
import "core:mem"
import "core:slice"
import "core:strings"
import "core:time"

/*
Most of the time goes into attempts that fail. So for every theorem the cache also has what worked: the invariants, and the strategy
for each check. When something has changed then a proof begins with that. Nothing of it has to be right, because all checks are proved
again. Only what a question was is trusted, see questions.odin, and therefore never read from a file that comes with the code.
*/

How :: struct {
	invariants: []Kept_Invariant,
	steps: []byte,
	lemmas: []string,
	answers: []byte, // the ones without a proof, see expects_no_proof()
	induction: int, // which one, for a lemma
	was_together: bool, // with others, see prove_together()
}

Kept_Invariant :: struct {
	text: string,
	loop: int, // another one can have the same guess, and it isn't true there
}

Remembered :: struct {
	what: u64,
	milliseconds, seed: u16,
	strategy: Strategy,
	variant, lemmas: u8,
	without: Detours,
	is_strict: bool,
	question: Fingerprint,
}

Found_Proof :: struct {
	strategy: Strategy,
	variant: int,
	seed, milliseconds: u32,
	is_strict: bool,
	detours: Detours,
	lemmas: string,
	question: Fingerprint,
}

// What it is about, and not how a message says that
hash_of_check :: proc(check: Check) -> u64 {
	seed := hash.fnv64a({u8(check.goal.kind), u8(min(check.candidate, 1))})
	for text in ([?]string{check.goal.clause, check.goal.whose, check.goal.called_from}) do seed = hash.fnv64a(transmute([]byte)text, seed ~ u64(len(text)))
	return seed
}

how_it_was_proved :: proc(states: []Check_State) -> (how: How) {
	if len(verifier.checks) > 0 do how.induction = verifier.checks[0].way
	invariants: [dynamic]Kept_Invariant
	lemmas: [dynamic]string
	steps: [dynamic]Remembered
	for candidate, i in verifier.candidates do if i > 0 && candidate.is_used && !candidate.is_measure do append(&invariants, Kept_Invariant{candidate.text, candidate.loop})
	for state, i in states {
		check := verifier.checks[i]
		if .Proved not_in state.flags || state.milliseconds == 0 do continue
		if check.candidate > 0 && !verifier.candidates[check.candidate].is_used do continue
		step := Remembered{what = hash_of_check(check), milliseconds = u16(state.milliseconds), seed = u16(state.seed), strategy = state.strategy, variant = u8(state.variant)}
		step.without, step.is_strict, step.question = state.detours, state.is_strict, state.question
		if state.proof.lemmas != "" {
			position, is_there := slice.linear_search(lemmas[:], state.proof.lemmas)
			if !is_there {
				position = len(lemmas)
				append(&lemmas, state.proof.lemmas)
			}
			step.lemmas = u8(min(position + 1, int(max(u8))))
		}
		append(&steps, step)
	}
	how.invariants, how.lemmas = invariants[:], lemmas[:]
	how.steps, how.answers = slice.clone(slice.to_bytes(steps[:])), slice.clone(slice.to_bytes(answers_now[:]))
	return
}

steps_of :: proc(how: How) -> []Remembered { return copied(how.steps, Remembered) }

// The bytes from a file can begin anywhere.
copied :: proc(bytes: []byte, $T: typeid) -> []T {
	all := make([]T, len(bytes) / size_of(T))
	mem.copy(raw_data(all), raw_data(bytes), len(all) * size_of(T))
	return all
}

without_questions :: proc(how: How) -> How {
	how := how
	steps := steps_of(how)
	for &step in steps do step.question = {}
	how.steps, how.answers = slice.clone(slice.to_bytes(steps)), nil
	return how
}

remembered_step :: proc(check: Check) -> (step: Remembered, ok: bool) {
	steps := steps_of(verifier.theorem.how)
	if len(steps) == 0 do return
	what := hash_of_check(check)
	for step in steps do if step.what == what && step.milliseconds > FIRST_MILLISECONDS && step.lemmas == 0 do return step, true
	return
}

attempts_as_before :: proc(states: []Check_State, positions: []int) -> (attempts: []Attempt, misses_lemma: bool) {
	queue: [dynamic]Attempt
	how := verifier.theorem.how
	steps := steps_of(how)
	used := make([]bool, len(steps))
	groups: map[Remembered]int
	for i in positions {
		check := verifier.checks[i]
		what := hash_of_check(check)
		found := -1
		for step, j in steps do if step.what == what {
			if found < 0 || used[found] do found = j
			if !used[j] do break
		}
		if found < 0 do continue
		used[found] = true
		step := steps[found]
		lemmas := how.lemmas[step.lemmas-1] if step.lemmas > 0 && int(step.lemmas) <= len(how.lemmas) else ""
		if !are_there(lemmas) {
			misses_lemma = true
			continue
		}
		attempt := Attempt{strategy = step.strategy, milliseconds = u32(step.milliseconds), seed = u32(step.seed), variant = int(step.variant), is_strict = step.is_strict, lemmas = lemmas, is_known = true, fixed = AT_ONCE}
		attempt.without = step.without
		is_alone := step.lemmas > 0 || step.strategy == .Unfold_With_Lemmas || step.strategy == .Products || step.milliseconds > FIRST_MILLISECONDS
		step.what = 0
		if .Together in step.without || verifier.wants_cores do step.question = {} // the others were one question together
		if at, is_known := groups[step]; is_known && !is_alone && len(queue[at].checks) < CHECKS_AT_ONCE {
			queue[at].checks = slice.concatenate([][]int{queue[at].checks, {i}})
			continue
		}
		attempt.checks = slice.clone([]int{i})
		if !is_alone do groups[step] = len(queue)
		append(&queue, attempt)
	}
	return queue[:], misses_lemma
	are_there :: proc(names: string) -> bool {
		names := names
		search: for name in strings.split_lines_iterator(&names) {
			for axiom in verifier.axioms do if strings.has_prefix(name, "axiom ") && axiom.name == name[len("axiom "):] do continue search
			for lemma in verifier.lemma_theorems do if lemma.key == name && may_find(verifier.theorem, lemma) do continue search
			return false
		}
		return true
	}
}

// What is proved in the same way as the last time doesn't have to be searched for. Without all of the invariants nothing counts.
prove_as_before :: proc(states: []Check_State, way: int, work: ^time.Duration) -> (misses_lemma: bool) {
	how := verifier.theorem.how
	for answer in copied(how.answers, Answer) do answers_before[answer.question] = answer.kind
	if len(how.steps) == 0 && len(how.invariants) == 0 do return
	for step in steps_of(how) do if step.question != {} do proved_questions[step.question] = true
	for &candidate, i in verifier.candidates do candidate.is_used = i > 0 && !candidate.is_measure && slice.contains(how.invariants, Kept_Invariant{candidate.text, candidate.loop})
	positions: [dynamic]int
	for check, i in verifier.checks {
		if check.way == way && !check.is_about_requires && (check.candidate == 0 || verifier.candidates[check.candidate].is_used) do append(&positions, i)
	}
	attempts: []Attempt
	attempts, misses_lemma = attempts_as_before(states, positions[:])
	decide(states, positions[:], .As_Before, work, attempts)
	for i in positions do if verifier.checks[i].candidate > 0 && .Proved not_in states[i].flags {
		slice.zero(states)
		for &candidate in verifier.candidates do candidate.is_used = false
		return
	}
	for i in positions do if .Proved not_in states[i].flags do states[i] = {}
	return
}
