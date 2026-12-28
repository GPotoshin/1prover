package main

import "core:encoding/json"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:time"

Statistics :: struct {
	print_names: bool,
	files, lines, imported_files, unreadable, broken, without_clauses: int,
	trusted, supposed, found, proved, from_cache, failures_from_cache, unsure_to_end, with_axioms, not_proved, wrong, not_verified, unbroken, partly_tried, not_run: int,
	time: time.Duration,
	failures: [dynamic]string,
	longest_path: int,
	slowest_proc, slowest_check: Spot,
	checks: int,
}

Spot :: struct {
	time: time.Duration,
	name, place, what: string,
}

note_time :: proc(slowest: ^Spot, spot: Spot) { if spot.time > slowest.time do slowest^ = spot }

show_time :: proc(duration: time.Duration) -> string {
	if duration >= time.Second do return fmt.tprintf("%.2f s", time.duration_seconds(duration))
	return fmt.tprintf("%.1f ms", time.duration_milliseconds(duration))
}

statistics: Statistics

WORTH_A_BUDGET :: 100

counts_since :: proc(before: Statistics) -> string {
	now := statistics
	parts: [dynamic]string
	add_count :: proc(parts: ^[dynamic]string, count: int, what: string, color: Color) {
		if count > 0 do append(parts, paint(fmt.aprintf("%d %s", count, what), color))
	}
	add_count(&parts, now.proved - before.proved, "proved", .Green)
	details: [dynamic]string
	if count := now.unsure_to_end - before.unsure_to_end; count > 0 do append(&details, fmt.aprintf("%d if %s", count, "it terminates" if count == 1 else "they terminate"))
	if count := now.with_axioms - before.with_axioms; count > 0 do append(&details, fmt.aprintf("%d with axioms", count))
	if len(details) > 0 && len(parts) > 0 do parts[0] = fmt.aprintf("%s (%s)", parts[0], strings.join(details[:], ", "))
	add_count(&parts, now.trusted - before.trusted, "trusted", .Yellow)
	add_count(&parts, now.supposed - before.supposed, "supposed", .Yellow)
	add_count(&parts, now.found - before.found, "found", .Green)
	wrong := now.wrong - before.wrong
	add_count(&parts, wrong, "wrong", .Red)
	add_count(&parts, now.not_proved - before.not_proved - wrong, "not proved", .Red)
	add_count(&parts, now.not_verified - before.not_verified, "not verified", .Red)
	add_count(&parts, now.unbroken - before.unbroken, "not broken by any run", .Green)
	add_count(&parts, now.partly_tried - before.partly_tried, "partly tried", .Yellow)
	add_count(&parts, now.not_run - before.not_run, "never ran", .Yellow)
	return strings.join(parts[:], ", ") if len(parts) > 0 else "nothing to prove"
}

has_failures :: proc() -> bool { return len(statistics.failures) > 0 || statistics.not_verified > 0 || statistics.unreadable > 0 || statistics.broken > 0 }

ENDLESS_EXIT :: 2

// One status for the CLI and the machine-readable report.
exit_status :: proc() -> int {
	if is_time_up do return TIMEOUT_EXIT
	if is_interrupted do return 130
	if has_failures() || report.error != "" do return 1
	if statistics.unsure_to_end > 0 do return ENDLESS_EXIT
	return 0
}

log_endless_exit :: proc() {
	if exit_status() == ENDLESS_EXIT do log_line("exit 2: termination remains unproved for %d procedure%s", statistics.unsure_to_end, "" if statistics.unsure_to_end == 1 else "s")
}

log_statistics :: proc() {
	stats := statistics
	total := stats.proved + stats.not_proved + stats.not_verified + stats.trusted + stats.supposed + stats.found + stats.unbroken + stats.partly_tried + stats.not_run
	if stats.print_names {
		log_line("")
		if len(stats.failures) > 0 {
			log_line("%s", paint("wrong:" if options.try else "not proved:", .Red))
			for failure in stats.failures do log_line("  %s", failure)
			log_line("")
		}
		log("%d file%s", stats.files, "" if stats.files == 1 else "s")
		if stats.imported_files > 0 do log(" and %d that they use", stats.imported_files)
		if stats.without_clauses > 0 do log(" (%d without clauses)", stats.without_clauses)
		if stats.unreadable > 0 do log(", %s", paint(fmt.tprintf("%d FAILED TO READ OR PARSE", stats.unreadable), .Red))
		log(", %d procedures and lemmas: ", total)
	} else if total < 2 {
		if total == 0 && !has_failures() do log_line("%s", counts_since({}))
		log_endless_exit()
		return
	}
	log_line("%s", counts_since({}))
	log("%s", show_time(time.tick_since(sections[0].start)))
	if stats.from_cache > 0 do log(", %d from the cache", stats.from_cache)
	if stats.failures_from_cache > 0 do log(", -again tries %s once more", "the one that isn't proved" if stats.failures_from_cache == 1 else "what isn't proved")
	if options.times do log(", %d checks", stats.checks)
	if stats.time > 0 && stats.lines >= WORTH_A_BUDGET && options.only == "" && !options.mutate && options.stable == 0 {
		log(" for %d lines, %.1f s per 1000", stats.lines, time.duration_seconds(time.tick_since(sections[0].start)) * 1000 / f64(stats.lines))
	}
	if stats.time > 0 do log(", %s of work on %d processes at once", show_time(stats.time), job_count())
	log_line("")
	log_endless_exit()
	if stats.time == 0 || !stats.print_names && !options.times do return
	slowest := stats.slowest_proc
	log_line("slowest one:   %8s  %s: %s", show_time(slowest.time), slowest.place, slowest.name)
	// With -only the slowest check often belongs to what the chosen one calls, and its reason names it. The result is enough.
	slowest = stats.slowest_check
	if slowest.time > 0 && options.only == "" do log_line("slowest check: %8s  %s: %s, what it had to show: %s", show_time(slowest.time), slowest.place, slowest.name, slowest.what)
}

Report :: struct {
	proved: bool,
	exit_code: int,
	interrupted: bool,
	summary: string,
	error: string `json:",omitempty"`, // when nothing could be verified, like a file that isn't there
	lines: int,
	milliseconds, work_milliseconds: f64,
	theorems: [dynamic]Reported_Theorem,
	messages: [dynamic]Message,
}

Reported_Theorem :: struct {
	name, file: string,
	line: int,
	result: string,
	reason: string `json:",omitempty"`,
	from_cache: bool,
	milliseconds: f64,
	notes: []string,
}

Message :: struct {
	file: string,
	line: int,
	kind: string, // like WRONG, NOT PROVED, UNKNOWN or NOT VERIFIED
	theorem, text: string,
	details: [dynamic]string,
}

report: Report

// All of them look the same, see log.odin: path:line: KIND in theorem: text, and the lines after it that begin with a space.
messages_in :: proc(log: string, messages: ^[dynamic]Message) {
	log := log
	is_in_one := false
	for line in strings.split_lines_iterator(&log) {
		if strings.has_prefix(line, " ") {
			if is_in_one do append(&messages[len(messages)-1].details, strings.trim_space(line))
			continue
		}
		is_in_one = false
		end := strings.index(line, ": ")
		if end < 0 do continue
		colon := strings.last_index_byte(line[:end], ':')
		if colon < 0 do continue
		number := strconv.parse_int(line[colon+1:end], 10) or_continue
		message := Message{file = line[:colon], line = number, text = line[end+2:]}
		if colon = strings.index(message.text, ": "); colon >= 0 {
			head, _, name := strings.partition(message.text[:colon], " in ")
			if head != "" && head == strings.to_upper(head, context.temp_allocator) do message.kind, message.theorem, message.text = head, name, message.text[colon+2:]
		}
		append(messages, message)
		is_in_one = true
	}
}

// Nothing was verified, but a program that reads JSON should still get an answer.
write_error_report :: proc(message: string) {
	report.summary = "nothing was verified"
	report.error = message
	append(&report.messages, Message{file = options.file_name, kind = "NOT VERIFIED", text = message})
	write_report()
}

write_report :: proc() {
	report.exit_code = exit_status()
	report.interrupted = is_interrupted
	report.proved = report.exit_code == 0 && !options.try && statistics.proved > 0
	if report.error == "" do report.summary = counts_since({})
	report.lines = statistics.lines
	if len(sections) > 0 do report.milliseconds = time.duration_milliseconds(time.tick_since(sections[0].start))
	report.work_milliseconds = time.duration_milliseconds(statistics.time)
	// Use ownership, not a name lookup. A refusal may originate inside
	// an inlined callee, and unrelated packages can use the same name.
	for entry in log_entries {
		start := len(report.messages)
		messages_in(strings.to_string(entry.text), &report.messages)
		if entry.result_index == 0 do continue
		row := &report.theorems[entry.result_index-1]
		for message in report.messages[start:] {
			if message.kind == "" || message.text == "" do continue
			if row.reason != "" && message.kind != "WRONG" do continue
			row.reason = message.text
			if message.theorem != "" && message.theorem != row.name do row.reason = fmt.aprintf("in %s — %s", message.theorem, message.text)
		}
	}
	text, error := json.marshal(report, {pretty = true, use_spaces = true, spaces = 2})
	if error == nil do os.write_string(os.stdout, fmt.tprintf("%s\n", text))
}
