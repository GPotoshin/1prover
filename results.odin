package main

import "core:fmt"
import "core:slice"
import "core:strings"
import "core:time"

finish_package :: proc(pkg: ^Package) {
	verifier = &pkg.verifier
	context.allocator = allocator_of(pkg)
	find_reliable(pkg)
	forget_found_lemmas(pkg)
	if !is_interrupted {
		write_proved_places(pkg)
		save_cache(pkg, true)
	}
	for theorem in verifier.all do finish_log_entry(theorem.entry)
	for &source in verifier.sources do if source.title != nil {
		log_to(source.results)
		log_results(&source)
		finish_log_entry(source.title)
		finish_log_entry(source.results)
	}
}

find_reliable :: proc(pkg: ^Package) {
	for other in pkg.imports do find_reliable(other)
	for theorem in pkg.verifier.all {
		theorem.is_reliable = is_proved(theorem) && !theorem.interrupted
		if endless_in_clauses(theorem) != nil do theorem.is_reliable = false
	}
	axioms := pkg.verifier.about_axioms
	is_doubted := axioms != nil && axioms.state == .Not_Proved
	if is_doubted do axioms.is_reliable = true
	for changed := true; changed; {
		changed = false
		for theorem in pkg.verifier.all do if theorem.is_reliable && !theorem.is_about_axioms {
			for callee in theorem.calls do if !real(callee).is_reliable {
				theorem.is_reliable = false
				changed = true
			}
		}
		if !changed && is_doubted {
			is_doubted = false
			axioms.is_reliable = false
			for callee in axioms.calls do if !real(callee).is_reliable do axioms.is_reliable, axioms.state = true, .Proved
			changed = !axioms.is_reliable
		}
	}
}

// The value of a procedure that never returns can be anything, so also something that contradicts itself.
endless_in_clauses :: proc(theorem: ^Theorem) -> ^Theorem {
	for used in theorem.owner.verifier.procs do if theorem.needs[used] && used.in_clauses && !used.trusted && !used.needs[theorem] {
		for one in relied_on(used) do if may_not_terminate(one) do return one
	}
	return nil
}

some_of :: proc(names: []string) -> string {
	slice.sort(names)
	if len(names) > 5 do return fmt.aprintf("%s and %d more", strings.join(names[:4], ", "), len(names) - 4)
	return strings.join(names, ", ")
}

log_results :: proc(source: ^Source_File) {
	Line :: struct {
		name, result, time: string,
		theorem: ^Theorem,
		notes: [dynamic]string,
	}
	lines: [dynamic]Line
	before := statistics
	work: time.Duration
	for theorem in verifier.all {
		if theorem.state == .Not_Needed || source_of(line_of(theorem)) != source do continue
		if theorem.is_about_axioms {
			statistics.time += theorem.time
			work += theorem.time
			if theorem.is_reliable do continue
			if theorem.state != .Not_Tried {
				names: [dynamic]string
				for lemma in theorem.calls do append(&names, lemma.name)
				log_line("%s: %s: the axioms contradict each other%s, so they would prove anything", place(line_of(theorem)), paint("WRONG", .Red),
					fmt.aprintf(", as %s show%s", some_of(names[:]), "s" if len(names) == 1 else "") if len(names) > 0 else "")
			}
		}
		line := Line{name = theorem.name, theorem = theorem, result = "found" if theorem.is_discovered else "proved", time = "cache" if theorem.state == .In_Cache || theorem.is_failure_in_cache else strings.clone(show_time(theorem.time))}
		/*
		With -only it is the other way round than usual: what was asked about is what gets shown, and what it relies on is proved
		but not reported. The counts follow the lines, so that the file says "1 proved" and not "7 proved" above four lines that
		aren't there. A failure of something it relies on is not lost: find_reliable makes the one that was asked about fail too,
		and that one is counted and explained.
		*/
		is_shown := is_chosen(theorem.name)
		is_listed := is_shown
		defer if is_listed do append(&lines, line)
		if theorem.is_discovered {
			if is_shown do statistics.found += 1
			continue
		}
		fail :: proc(theorem: ^Theorem) { append(&statistics.failures, fmt.aprintf("%s: %s", place(line_of(theorem)), theorem.name, allocator = permanent_allocator)) }
		if theorem.interrupted || is_interrupted && theorem.state == .Postponed {
			if is_shown {
				statistics.not_proved += 1
				fail(theorem)
				append(&line.notes, stop_reason())
				log_line("%s: STOPPED in %s: %s", place(line_of(theorem)), theorem.name, line.notes[0])
			}
			line.result = "not proved"
			continue
		}
		if options.try && theorem.state != .Not_Proved {
			ran, is_all := theorem.was_run, theorem.unseen == 0
			if is_shown do statistics.unbroken += int(ran && is_all)
			if is_shown do statistics.partly_tried += int(ran && !is_all)
			if is_shown do statistics.not_run += int(!ran)
			line.result, line.time = "never ran" if !ran else "not broken" if is_all else "partly tried", ""
			continue
		}
		if theorem.state == .Not_Tried {
			if is_shown do statistics.not_verified += 1
			if is_shown do fail(theorem)
			line.result, line.time = "not verified", ""
			continue
		}
		if theorem.trusted {
			if is_shown do statistics.trusted += 1
			line.result, line.time = "trusted", ""
			append(&line.notes, "without a proof")
			continue
		}
		if theorem.is_failure_in_cache {
			statistics.from_cache += 1
			statistics.failures_from_cache += 1
		} else if theorem.state != .In_Cache {
			if is_shown do note_time(&statistics.slowest_proc, {theorem.time, theorem.name, fmt.aprint(place(line_of(theorem)), allocator = permanent_allocator), ""})
			statistics.time += theorem.time
			work += theorem.time
		} else do statistics.from_cache += 1
		if !theorem.is_reliable {
			if is_shown do statistics.not_proved += 1
			if is_shown do fail(theorem)
			is_wrong := options.try || theorem.is_wrong
			if is_shown do statistics.wrong += int(is_wrong)
			line.result = "wrong" if is_wrong else "not proved"
			if theorem.budget_hit && !is_wrong do append(&line.notes, "search budget exhausted")
			if is_proved(theorem) {
				others: [dynamic]string
				for callee in theorem.calls do if !real(callee).is_reliable do add_once(&others, callee.name)
				reason := some_of(others[:])
				if endless := endless_in_clauses(theorem); len(others) == 0 && endless != nil {
					reason = endless.name
					log_line("%s: %s in %s: it is about what '%s' returns, but that may run for ever. A decreases for it has to say what gets smaller", place(line_of(theorem)), paint("NOT PROVED", .Red), theorem.name, reason)
				} else do log_line("%s: %s in %s: it relies on %s, and that isn't proved", place(line_of(theorem)), paint("NOT PROVED", .Red), theorem.name, reason)
				append(&line.notes, fmt.aprintf("without %s", reason))
			}
			continue
		}
		if is_shown do statistics.proved += 1
		others: [dynamic]string
		for member in theorem.together do if member != theorem do append(&others, member.name)
		if len(others) > 0 do append(&line.notes, fmt.aprintf("together with %s", some_of(others[:])))
		has_floats, axioms, trusted, stopping := false, map[string]bool{}, map[string]bool{}, map[string]bool{}
		all := relied_on(theorem)
		for used in all {
			has_floats ||= used.has_floats
			if used.trusted do trusted[used.name] = true
			else if used.may_be_stopped do stopping[used.name] = true
			for axiom in used.relies_on do axioms[axiom.name] = true
		}
		if slice.any_of_proc(all, may_not_terminate) {
			if is_shown do statistics.unsure_to_end += 1
			append(&line.notes, "if it terminates")
		}
		if has_floats do append(&line.notes, "if no float is NaN or infinite")
		if options.attempts do for used in theorem.found do append(&line.notes, fmt.aprintf("with %s", used.name))
		if len(axioms) > 0 {
			if is_shown do statistics.with_axioms += 1
			append(&line.notes, fmt.aprintf("relying on the axiom%s %s", "s" if len(axioms) > 1 else "", some_of(slice.map_keys(axioms) or_else nil)))
		}
		if len(trusted) > 0 do append(&line.notes, fmt.aprintf("trusting %s", some_of(slice.map_keys(trusted) or_else nil)))
		if len(stopping) > 0 do append(&line.notes, fmt.aprintf("if no ensure stops it in %s", some_of(slice.map_keys(stopping) or_else nil)))
		is_listed = is_shown && (!options.watch || theorem.state != .In_Cache)
	}
	for axiom in verifier.axioms do if (options.only == "" || len(lines) > 0) && source_of(axiom.place.line) == source && (source.is_asked || len(lines) > 0) {
		statistics.supposed += 1
		append(&lines, Line{name = axiom.name, result = "supposed"})
	}
	if options.json do for line in lines {
		one := Reported_Theorem{name = line.name, file = source.path, result = line.result, notes = slice.clone(line.notes[:], permanent_allocator)}
		if line.theorem != nil do one.line, one.from_cache, one.milliseconds = line_in_file(line_of(line.theorem)), line.theorem.state == .In_Cache || line.theorem.is_failure_in_cache, time.duration_milliseconds(line.theorem.time)
		if one.result == "not proved" || one.result == "not verified" || one.result == "wrong" {
			line.theorem.entry.result_index = len(report.theorems) + 1
			if len(one.notes) > 0 do one.reason = one.notes[0]
		}
		append(&report.theorems, one)
	}
	if (statistics.print_names || !source.is_asked) && (options.only == "" || len(lines) > 0) {
		if len(lines) == 0 && !source.is_asked do return
		if !source.is_asked do statistics.imported_files += 1
		is_good := statistics.not_proved == before.not_proved && statistics.not_verified == before.not_verified
		log_to(source.title)
		log_line("%s  %s  %s", paint(fmt.tprintf("%-*s", statistics.longest_path, path_in_collection(source.path)), .Bold),
			paint(fmt.tprintf("%9s", show_time(work) if work > 0 || !is_good else "cache" if statistics.from_cache > before.from_cache else ""), .Dim), counts_since(before))
	}
	if (statistics.print_names || !source.is_asked) && !options.all && !options.watch && options.only == "" do return
	width := 0
	for line in lines do if line.result != "found" do width = max(width, len(line.name))
	for line in lines do if line.result != "found" {
		color: Color = .Green if line.result == "proved" || line.result == "not broken" else .Yellow if line.result == "trusted" || line.result == "supposed" || line.result == "never ran" || line.result == "partly tried" else .Red
		log("  %-*s  %s  %s", width, line.name, paint(fmt.tprintf("%-12s", line.result), color), paint(fmt.tprintf("%9s", line.time), .Dim))
		if len(line.notes) > 0 do log("  %s", strings.join(line.notes[:], ", "))
		for len(log_entry.text.buf) > 0 && log_entry.text.buf[len(log_entry.text.buf)-1] == ' ' do pop(&log_entry.text.buf)
		log_line("")
	}
	if statistics.found == before.found do return
	log_line("  with lemmas that nobody has written:")
	for line in lines do if line.result == "found" do log_line("    %s  %s", line.name, paint(line.time, .Dim))
}
