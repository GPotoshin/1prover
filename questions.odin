package main

import "core:crypto/sha2"
import "core:hash"
import "core:slice"
import "z3"

/*
What Z3 has refuted once stays refuted. So a proof is remembered together with its question: a hash of everything that was asserted, where a
name is only the number of its first appearance. It is still the same one after something was renamed or moved, or if another strategy or a
newer odin-prover asks. The text behind the hash says everything that has a meaning, and the hash is one that nobody can find twice.
*/

Fingerprint :: distinct [2]u64 // {} if there is none

Question :: struct {
	facts, marks: [dynamic]Term, // a fact with a mark is one that Z3 says whether it was needed
}

as_asserted :: proc(formula: Term) -> Term {
	formula := revealed(formula) if !verifier.is_lean else with_open_preds(formula) if is_following_steps else formula
	return with_exact_strings(formula) if verifier.strings.are_exact else formula
}

add_to_question :: proc(question: ^Question, formula: Term, mark: Term = nil) {
	append(&question.facts, as_asserted(formula))
	append(&question.marks, mark)
}

// Z3 rewrites each of them at once, and that takes as long as everything before.
assert_all :: proc(solver: ^z3.Solver, question: Question) {
	for fact, i in question.facts {
		if mark := question.marks[i]; mark == nil do z3.solver_assert(z3_context, solver, fact)
		else do z3.solver_assert_and_track(z3_context, solver, fact, mark)
	}
}

proved_questions: map[Fingerprint]bool // of this theorem, from the last time and since then
last_proved: Fingerprint // by this process
was_known: bool

is_proved_already :: proc(facts: []Term) -> bool {
	if len(proved_questions) == 0 || verifier.wants_cores || options.log_z3 do return false
	question := fingerprint_of(facts)
	if question not_in proved_questions do return false
	last_proved, was_known = question, true
	return true
}

note_proof :: proc(facts: []Term) { if !verifier.wants_cores do last_proved, was_known = fingerprint_of(facts), false }

// Do the requires or the axioms contradict each other, and does a loop end in this way? There most answers are a no, and that is only
// remembered to save time.
expects_no_proof :: proc(check: Check) -> bool {
	return check.is_about_requires || verifier.theorem.is_about_axioms || check.candidate > 0 && verifier.candidates[check.candidate].is_measure
}

answers_before: map[Fingerprint]byte
answers_now: [dynamic]Answer
first_question: Fingerprint // of an attempt. With the same one everything after it is the same too
way_to_ask: u64 // 0 if an answer isn't remembered
known_answer: byte

begin_to_ask :: proc(attempt: Attempt, check: Check) {
	way := [?]u64{u64(attempt.strategy), u64(attempt.milliseconds), u64(attempt.seed), u64(attempt.variant), u64(attempt.is_strict), u64(attempt.is_lean), u64(transmute(u8)attempt.without), u64(options.seed)}
	first_question, known_answer, way_to_ask = {}, 0, hash.fnv64a(slice.to_bytes(way[:])) if expects_no_proof(check) else 0
}

is_answered_already :: proc(facts: []Term) -> bool {
	if way_to_ask == 0 || first_question != {} do return false
	first_question = fingerprint_of(facts)
	if first_question == {} do return false
	first_question[0] ~= way_to_ask
	known_answer = answers_before[first_question] if !options.log_z3 else 0
	return known_answer != 0
}

Description :: struct {
	text: [dynamic]u32,
	numbers: map[rawptr]u32,
	members: map[^z3.Func_Decl]bool, // the functions that belong to a type
	is_incomplete: bool, // there is something in it that nothing here can describe
}

fingerprint_of :: proc(facts: []Term) -> Fingerprint {
	d: Description
	defer {
		delete(d.text)
		delete(d.numbers)
		delete(d.members)
	}
	for fact in facts do describe_term(&d, fact)
	if d.is_incomplete do return {}
	h: sha2.Context_256
	digest: [sha2.DIGEST_SIZE_256]byte
	sha2.init_256(&h)
	sha2.update(&h, slice.to_bytes(d.text[:]))
	sha2.final(&h, digest[:])
	halves := transmute([2][2]u64)digest
	return Fingerprint(halves[0])
}

is_new :: proc(d: ^Description, thing: rawptr) -> bool {
	number, is_known := d.numbers[thing]
	if !is_known {
		number = u32(len(d.numbers))
		d.numbers[thing] = number
	}
	append(&d.text, number)
	return !is_known
}

describe_text :: proc(d: ^Description, text: string) {
	append(&d.text, u32(len(text)))
	for i in 0..<len(text) do append(&d.text, u32(text[i]))
}

describe_term :: proc(d: ^Description, a: Term) {
	if !is_new(d, a) do return
	kind := ast_kind(a)
	append(&d.text, u32(kind))
	describe_sort(d, sort_in(a))
	#partial switch kind {
	case .NUMERAL_AST: describe_text(d, string(z3.get_numeral_string(z3_context, a)))
	case .VAR_AST: append(&d.text, z3.get_index_value(z3_context, a))
	case .QUANTIFIER_AST:
		count := z3.get_quantifier_num_bound(z3_context, a)
		append(&d.text, u32(is_forall(a)), count)
		for i in 0..<count do describe_sort(d, z3.get_quantifier_bound_sort(z3_context, a, i))
		describe_term(d, body_of(a))
	case .APP_AST:
		is_text := z3.is_string(z3_context, a)
		append(&d.text, u32(is_text))
		if is_text {
			text := make([]u32, z3.get_string_length(z3_context, a), context.temp_allocator)
			if len(text) > 0 do z3.get_string_contents(z3_context, a, u32(len(text)), raw_data(text))
			append(&d.text, u32(len(text)))
			append(&d.text, ..text)
			return
		}
		describe_function(d, function_of(a))
		append(&d.text, u32(argument_count(a)))
		for i in 0..<argument_count(a) do describe_term(d, argument(a, i))
	case: d.is_incomplete = true
	}
}

describe_function :: proc(d: ^Description, f: ^z3.Func_Decl) {
	if !is_new(d, f) do return
	kind := function_kind(f)
	append(&d.text, u32(kind), z3.get_domain_size(z3_context, f))
	for i in 0..<z3.get_domain_size(z3_context, f) do describe_sort(d, z3.get_domain(z3_context, f, i))
	describe_sort(d, z3.get_range(z3_context, f))
	switch kind {
	case z3.OP_UNINTERPRETED: // nothing is known about it
	case z3.OP_DT_CONSTRUCTOR..=z3.OP_DT_ACCESSOR: if f not_in d.members do d.is_incomplete = true
	case z3.OP_RECURSIVE:
		definition, is_defined := verifier.recursive_definitions[f]
		if !is_defined do d.is_incomplete = true
		for parameter in definition.parameters do describe_term(d, parameter)
		if is_defined do describe_term(d, definition.body)
	case:
		describe_text(d, string(z3.get_symbol_string(z3_context, z3.get_decl_name(z3_context, f))))
		append(&d.text, z3.get_decl_num_parameters(z3_context, f))
		for i in 0..<z3.get_decl_num_parameters(z3_context, f) {
			kind := z3.get_decl_parameter_kind(z3_context, f, i)
			append(&d.text, u32(kind))
			#partial switch kind {
			case .INT: append(&d.text, u32(z3.get_decl_int_parameter(z3_context, f, i)))
			case .SYMBOL: describe_text(d, string(z3.get_symbol_string(z3_context, z3.get_decl_symbol_parameter(z3_context, f, i))))
			case .SORT: describe_sort(d, z3.get_decl_sort_parameter(z3_context, f, i))
			case .AST: describe_term(d, z3.get_decl_ast_parameter(z3_context, f, i))
			case .FUNC_DECL: describe_function(d, z3.get_decl_func_decl_parameter(z3_context, f, i))
			case .RATIONAL: describe_text(d, string(z3.get_decl_rational_parameter(z3_context, f, i)))
			case: d.is_incomplete = true
			}
		}
	}
}

describe_sort :: proc(d: ^Description, sort: ^z3.Sort) {
	if !is_new(d, sort) do return
	kind := z3.get_sort_kind(z3_context, sort)
	append(&d.text, u32(kind))
	#partial switch kind {
	case .UNINTERPRETED_SORT, .BOOL_SORT, .INT_SORT, .REAL_SORT, .CHAR_SORT:
	case .BV_SORT: append(&d.text, z3.get_bv_sort_size(z3_context, sort))
	case .SEQ_SORT: describe_sort(d, z3.get_seq_sort_basis(z3_context, sort))
	case .ARRAY_SORT:
		append(&d.text, z3.get_array_arity(z3_context, sort))
		for i in 0..<z3.get_array_arity(z3_context, sort) do describe_sort(d, z3.get_array_sort_domain_n(z3_context, sort, i))
		describe_sort(d, z3.get_array_sort_range(z3_context, sort))
	case .DATATYPE_SORT:
		count := z3.get_datatype_sort_num_constructors(z3_context, sort)
		append(&d.text, count)
		for i in 0..<count {
			maker := z3.get_datatype_sort_constructor(z3_context, sort, i)
			describe_member(d, maker)
			describe_member(d, z3.get_datatype_sort_recognizer(z3_context, sort, i))
			append(&d.text, z3.get_domain_size(z3_context, maker))
			for j in 0..<z3.get_domain_size(z3_context, maker) {
				describe_member(d, z3.get_datatype_sort_constructor_accessor(z3_context, sort, i, j))
				describe_sort(d, z3.get_domain(z3_context, maker, j))
			}
		}
	case: d.is_incomplete = true
	}
	describe_member :: proc(d: ^Description, f: ^z3.Func_Decl) {
		is_new(d, f)
		d.members[f] = true
	}
}
