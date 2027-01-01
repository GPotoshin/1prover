package main

import "core:encoding/cbor"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import "core:time"

/*
What was found out about some code is worth more than one run, and more than one computer.

	1prover -save-knowledge src    writes src/1prover.cbor: for every theorem the strategies, seeds and invariants that prove it, and what
	                              else is always true in its loops. Whoever verifies the code later begins with that, also after changes
	1prover -annotate:copy src    writes a copy of the code into another directory, with everything in it that was found. The invariants that
	                              a proof needs are clauses there, so the copy is proved without a guess, and the rest are comments

The file can only make a proof faster. Every check is still proved again, so it doesn't matter who has written it, or if it is outdated.
*/

KNOWLEDGE_FILE :: "1prover.cbor"
KNOWLEDGE_FORMAT :: 2
MOST_FACTS :: 8 // of a loop that nothing needs

Fact :: struct {
	line: int,
	text: string,
	is_clause, is_needed: bool, // it can be written down as an invariant, and the proof needs it
}

Known_Theorem :: struct {
	code_hash: string,
	how: How,
	facts: []Fact, // the lines begin at the procedure
}

Knowledge :: struct {
	format: int,
	theorems: map[string]Known_Theorem,
}

read_knowledge :: proc(directory: string) -> (known: Knowledge) {
	bytes, error := os.read_entire_file(fmt.tprintf("%s/%s", directory, KNOWLEDGE_FILE), context.allocator)
	if error != nil || cbor.unmarshal(bytes, &known) != nil || known.format != KNOWLEDGE_FORMAT do return {}
	return
}

find_knowledge :: proc(theorem: ^Theorem) -> (known: Known_Theorem, is_there: bool) {
	theorems := verifier.cache.known.theorems
	if known, is_there = theorems[cache_name(theorem)]; is_there || theorem.lemma != nil || len(theorems) == 0 do return
	hash := hash_of_body(theorem)
	for _, other in theorems do if other.code_hash == hash do return other, true
	return
}

// All guesses that are true, whether the proof needs them or not
facts_of :: proc(theorem: ^Theorem, work: ^time.Duration) -> []Fact {
	facts: [dynamic]Fact
	is_needed := needed_candidates(work)
	add :: proc(facts: ^[dynamic]Fact, is_needed: []bool) {
		for candidate, i in verifier.candidates do if candidate.is_used && candidate.clause != nil {
			text := text_to_copy(candidate)
			is_there := false
			for fact in facts do is_there ||= fact.text == text && fact.line == candidate.line
			if !is_there do append(facts, Fact{candidate.line, strings.clone(text), strings.count(text, "#") == strings.count(text, REAL_MARK) && candidate.returns == "" && (text != readable(candidate.text) || text == text_of_new_node(candidate.clause)), is_needed[i]})
		}
	}
	add(&facts, is_needed)
	use_candidates(make([]Check_State, len(verifier.checks)), work)
	slice.fill(is_needed, false)
	add(&facts, is_needed)
	slice.stable_sort_by(facts[:], proc(a, b: Fact) -> bool { return a.is_needed && !b.is_needed || a.is_needed == b.is_needed && len(a.text) < len(b.text) })
	return facts[:]
}

keep_knowledge :: proc() {
	for pkg in packages {
		verifier = &pkg.verifier
		if pkg.is_collection || !slice.any_of_proc(verifier.sources[:], proc(source: Source_File) -> bool { return source.is_asked }) do continue
		known := Knowledge{format = KNOWLEDGE_FORMAT}
		for theorem in verifier.all do if !theorem.is_about_axioms && !theorem.is_about_definitions && !theorem.is_discovered && !theorem.trusted {
			if !is_proved(theorem) {
				if before, is_there := find_knowledge(theorem); is_there do known.theorems[cache_name(theorem)] = before
				continue
			}
			facts := slice.clone(theorem.facts)
			for &fact in facts do fact.line -= line_of(theorem)
			if before, is_there := find_knowledge(theorem); is_there && len(facts) == 0 do facts = before.facts
			known.theorems[cache_name(theorem)] = {hash_of_body(theorem) if theorem.lemma == nil else "", without_questions(theorem.how), facts}
		}
		if len(known.theorems) == 0 do continue
		path := fmt.tprintf("%s/%s", pkg.directory, KNOWLEDGE_FILE)
		encoded, error := cbor.marshal(known, cbor.ENCODE_FULLY_DETERMINISTIC)
		if error == nil && os.write_entire_file(path, encoded) == nil do log_line("%s: %d theorems, %d bytes", path, len(known.theorems), len(encoded))
		else do log_line("%s can't be written", path)
	}
}

WRITTEN_BY :: "// Written by 1prover -annotate, and written again the next time."

// Does 'stronger' already say what 'weaker' says? Not a proof, only what the text shows: 'best_i <= i' is in
// '0 <= best_i && best_i <= i', so the second line adds nothing a reader needs.
text_already_says :: proc(stronger, weaker: string) -> bool {
	if stronger == weaker do return true
	if len(weaker) >= len(stronger) do return false
	for at := 0; at < len(stronger); {
		i := strings.index(stronger[at:], weaker)
		if i < 0 do return false
		start := at + i
		end := start + len(weaker)
		if (start == 0 || !is_name_byte(stronger[start-1])) && (end == len(stronger) || !is_name_byte(stronger[end])) do return true
		at = start + 1
	}
	return false
}

write_annotated :: proc(directory: string) {
	begin_entry()
	for pkg in packages {
		verifier = &pkg.verifier
		for &source in verifier.sources do if source.is_asked && source.file != nil && source.owner == pkg {
			lines: map[int][dynamic]string // what comes before a line of the file
			add :: proc(lines: ^map[int][dynamic]string, line: int, text: string) {
				if line not_in lines do lines[line] = {}
				append(&lines[line], strings.join(strings.fields(text), " "))
			}
			for theorem in verifier.all do if theorem.lit != nil && theorem.real == nil && source_of(line_of(theorem)) == &source {
				if is_proved(theorem) && !theorem.trusted {
					trusted: [dynamic]string
					for used in relied_on(theorem) do if used.trusted do add_once(&trusted, used.name)
					add(&lines, line_in_file(theorem.line), fmt.aprintf("// proved: all clauses, no index is out of bounds, %s%s", "but it may go on forever" if theorem.may_not_end else "and it always ends",
						fmt.tprintf(". It relies on %s, without a proof", some_of(trusted[:])) if len(trusted) > 0 else ""))
				} else if !theorem.trusted && theorem.state != .Not_Needed do add(&lines, line_in_file(theorem.line), "// not proved")
				others: map[int]int
				kept: map[int][dynamic]string // by the line of the loop, because two loops can need the same text
				for fact in theorem.facts {
					if !fact.is_needed do others[fact.line] += 1
					if others[fact.line] > MOST_FACTS do continue
					if fact.text == "" || fact.text == "true" do continue
					// What another line already says needs no line of its own: eight facts per loop of which five follow from
					// the others is how -annotate stops being read. Only what nothing needed is left out this way.
					is_implied := false
					for other in kept[fact.line] do is_implied ||= text_already_says(other, fact.text)
					if is_implied && !fact.is_needed do continue
					if !is_implied {
						if fact.line not_in kept do kept[fact.line] = {}
						append(&kept[fact.line], fact.text)
					}
					// A clause it reads back, so that the next run doesn't have to find it again. That is the round trip:
					// 'always true' is for what can't be written down as one.
					add(&lines, line_in_file(fact.line), fmt.aprintf("// @Verif invariant %s" if fact.is_clause else "// always true: %s", fact.text))
				}
			}
			if len(lines) == 0 do continue
			path := fmt.aprintf("%s/%s", strings.trim_right(directory, "/"), below(source.path, options.file_name))
			if before, error := os.read_entire_file(path, context.allocator); error == nil && !strings.has_prefix(string(before), WRITTEN_BY) {
				log_line("%s is there already, and it isn't written by 1prover -annotate, so it stays as it is", path)
				continue
			}
			b: strings.Builder
			fmt.sbprintln(&b, WRITTEN_BY)
			text, number := source.file.tree.src, 0
			for line in strings.split_lines_iterator(&text) {
				number += 1
				indentation := line[:len(line) - len(strings.trim_left(line, " \t"))]
				for new in lines[number] do fmt.sbprintf(&b, "%s%s\n", indentation, new)
				fmt.sbprintln(&b, line)
			}
			os.make_directory_all(directory_of(path))
			if os.write_entire_file(path, strings.to_string(b)) == nil do log_line("written: %s", path)
			else do log_line("%s can't be written", path)
		}
	}
}

// a/b/c.odin below a/b is c.odin
below :: proc(path, directory: string) -> string {
	base := fmt.tprintf("%s/", strings.trim_right(absolute_path(directory), "/"))
	whole := absolute_path(path)
	return whole[len(base):] if strings.has_prefix(whole, base) else whole[strings.last_index_byte(whole, '/')+1:]
}
