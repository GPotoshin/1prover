package main

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:terminal"

/*
Everything that belongs together goes into one entry of a list, like all that is found out about one theorem. Only finished ones are
written, in the order of the list. So the output is the same every time, whichever proof is done first. The process of a theorem
sends its log along with the results.
*/

Log_Entry :: struct {
	messages: [dynamic]Message, // see messages.odin
	open: strings.Builder, // the text after the last one
	is_finished, is_list: bool,
	result_index: int, // one-based JSON row owning the diagnostics in this entry
}

log_entries: [dynamic]^Log_Entry
log_written: int
log_entry: ^Log_Entry

/*
Where what a person reads goes. It is stdout, except with -json: then stdout carries nothing but the report, and every other
line goes to stderr. An editor reads stdout, a person reads stderr, and neither has to skip the other's text.
*/
human_out: ^os.File

// The same as fmt.print and fmt.printfln, but where a person reads them: stderr with -json.
say_human :: proc(format: string, arguments: ..any) { fmt.fprintf(human_out, format, ..arguments) }
say_human_line :: proc(format: string, arguments: ..any) { say_human(format, ..arguments); os.write_string(human_out, "\n") }

new_log_entry :: proc() -> ^Log_Entry {
	entry := new(Log_Entry, permanent_allocator)
	entry.open, entry.messages = strings.builder_make(permanent_allocator), make([dynamic]Message, permanent_allocator)
	return entry
}

add_log_entry :: proc() -> ^Log_Entry {
	entry := new_log_entry()
	if log_entries.allocator.procedure == nil do log_entries = make([dynamic]^Log_Entry, permanent_allocator)
	append(&log_entries, entry)
	return entry
}

finish_log_entry :: proc(entry: ^Log_Entry) {
	entry.is_finished = true
	write_log()
}

write_log :: proc() {
	if progress_is_shown && log_written < len(log_entries) && log_entries[log_written].is_finished do show_progress(nil, 0)
	for log_written < len(log_entries) && log_entries[log_written].is_finished {
		write_in_paragraphs(log_entries[log_written])
		log_written += 1
	}
	os.flush(human_out)
}

// Every message gets a paragraph of its own.
write_in_paragraphs :: proc(entry: ^Log_Entry) {
	@(static) in_message: bool
	@(static) was_blank := true
	finish_text(entry)
	for message, i in entry.messages {
		is_message := message.kind != .Text
		if (is_message || in_message) && !was_blank && (i > 0 || entry.is_list || is_message || !strings.has_prefix(message.text, " ")) do os.write_string(human_out, "\n")
		text := text_of_messages({message})
		in_message, was_blank = is_message, strings.has_suffix(text, "\n\n") || text == "\n"
		os.write_string(human_out, text)
	}
}

@(deferred_out = log_to_the_one_before)
log_to :: proc(entry: ^Log_Entry) -> ^Log_Entry {
	before := log_entry
	log_entry = entry
	return before
}

log_to_the_one_before :: proc(before: ^Log_Entry) { log_entry = before }

@(deferred_out = end_entry)
begin_entry :: proc() -> (before: ^Log_Entry) {
	before = log_entry
	log_entry = add_log_entry()
	return
}

end_entry :: proc(before: ^Log_Entry) {
	finish_log_entry(log_entry)
	log_entry = before
}

log :: proc(format: string, arguments: ..any) {
	runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()
	fmt.sbprintf(&log_entry.open, format, ..arguments)
}

log_line :: proc(format: string, arguments: ..any) {
	log(format, ..arguments)
	strings.write_byte(&log_entry.open, '\n')
}

// 'result' as a name, not as the first four letters of 'result_2' or of a longer word.
replace_whole_name :: proc(text, name, with: string) -> string {
	if name == "" do return text
	builder: strings.Builder
	rest := text
	for {
		i := strings.index(rest, name)
		if i < 0 do break
		strings.write_string(&builder, rest[:i])
		end := i + len(name)
		if i > 0 && is_name_byte(rest[i-1]) || end < len(rest) && is_name_byte(rest[end]) do strings.write_string(&builder, name)
		else do strings.write_string(&builder, with)
		rest = rest[end:]
	}
	strings.write_string(&builder, rest)
	return strings.to_string(builder)
}

is_name_byte :: proc(b: byte) -> bool { return b == '_' || b >= '0' && b <= '9' || b | 32 >= 'a' && b | 32 <= 'z' }

// A loop without an index has one inside of 1prover.
readable :: proc(text: string) -> string { return strings.replace_all(text, "#index", "this round") or_else text }

// What can be written down as an invariant, if it can. '#loop' is before the loop, and only a label could say that.
text_to_copy :: proc(candidate: Candidate) -> string {
	if candidate.clause == nil do return readable(candidate.text)
	text := text_of_new_node(candidate.clause)
	for name in ([]string{"#cut", "#same", "#element"}) do text = strings.replace_all(text, name, "k") or_else text
	if strings.contains(text, "#loop") || strings.contains(text, "#index") do return readable(candidate.text)
	hidden_name :: proc(text: string) -> int {
		for c, i in text do if c == '#' && !strings.has_prefix(text[i:], REAL_MARK) do return i
		return -1
	}
	for i := hidden_name(text); i >= 0; i = hidden_name(text) { // 'x in a' makes an index #x
		end := i + 1
		for end < len(text) && (text[end] == '_' || text[end] >= '0' && text[end] <= '9' || text[end] | 32 >= 'a' && text[end] | 32 <= 'z') do end += 1
		index, name := text[i:end], text[i+1:end]
		if range := fmt.tprintf("%s in 0..<len(", index); strings.has_prefix(text[i:], range) {
			list := text[i+len(range):]
			list = list[:max(strings.index_byte(list, ')'), 0)]
			element := fmt.tprintf("%s[%s]", list, index)
			if strings.count(text, index) == strings.count(text, element) + 1 {
				text, _ = strings.replace_all(text, element, name)
				text, _ = strings.replace_all(text, fmt.tprintf("%s%s)", range, list), fmt.tprintf("%s in %s", name, list))
				continue
			}
		}
		text, _ = strings.replace_all(text, index, fmt.tprintf("at_%s", name))
	}
	// A clause says 'result', a loop says the name of the variable that is returned. Show what would be written down,
	// and when 'result' cannot become a variable (the clause is about the value the procedure returns at the end, not
	// about what a variable holds in this round), say in words that cannot be mistaken for part of the formula.
	result_name := name_of_result(verifier.theorem)
	if candidate.returns != "" && result_name != "" && result_name != candidate.returns do text = replace_whole_name(text, result_name, candidate.returns)
	if result_name != "" && replace_whole_name(text, result_name, "") != text {
		text = fmt.tprintf("%s (with '%s' being what the procedure returns at the end)", text, result_name)
	}
	return text
}

Color :: enum {Red = 31, Green = 32, Yellow = 33, Bold = 1, Dim = 2}

is_terminal: bool
has_colors: bool

start_log :: proc() {
	is_terminal = terminal.is_terminal(human_out) && !options.json
	has_colors = is_terminal && os.get_env("NO_COLOR", context.allocator) == "" && os.get_env("TERM", context.allocator) != "dumb"
}

paint :: proc(text: string, color: Color) -> string { return fmt.tprintf("\x1b[%dm%s\x1b[0m", int(color), text) if has_colors else text }

progress_is_shown: bool

// What the progress line said last time, so that saying it again costs nothing.
last_progress: [200]u8
last_progress_length: int

show_progress :: proc(running: []Theorem_Job, waiting: int) {
	if !is_terminal || len(running) == 0 && !progress_is_shown do return
	line := strings.builder_make(context.temp_allocator)
	fmt.sbprint(&line, "\r\x1b[K")
	progress_is_shown = len(running) > 0
	if progress_is_shown {
		fmt.sbprintf(&line, "%d to prove: ", len(running) + waiting)
		length := 0
		for job, i in running {
			length += len(job.theorem.name) + 2
			if length > 50 {
				fmt.sbprint(&line, ", ...")
				break
			}
			if i > 0 do fmt.sbprint(&line, ", ")
			fmt.sbprint(&line, job.theorem.name)
		}
	}
	text := strings.to_string(line)
	// The scheduler asks on every pass, and the answer is usually the one it got
	// last time: writing it again is what makes the line flicker.
	if len(text) <= len(last_progress) && string(last_progress[:last_progress_length]) == text do return
	last_progress_length = min(len(text), len(last_progress))
	copy(last_progress[:], text)
	os.write_string(human_out, text)
}

// All messages start with path:line: so that an editor can jump there.

Failure :: struct {
	line: int,
	text: string,
}

// It returns false, so that it can be the end: return {}, not_verified(...)
not_verified :: proc(line: int, format: string, arguments: ..any) -> (ok: bool) { return not_verified_as(.Not_Verified, line, format, ..arguments) }

not_verified_as :: proc(kind: Message_Kind, line: int, format: string, arguments: ..any) -> (ok: bool) {
	verifier.last_failure = {line, fmt.aprintf(format, ..arguments)}
	if verifier.defining != nil || verifier.is_quiet do return false
	tell(kind, line, verifier.theorem.name, format, ..arguments)
	return false
}

// ", did you mean 'x'?" if only a letter or two are wrong
did_you_mean :: proc(name: string, known: ..[]string) -> string {
	best, fewest := "", 2 if len(name) < 4 else max(2, len(name) / 3) + 1
	for names in known do for other in names do if other != "" && other[0] != '#' && other != name {
		if wrong := strings.levenshtein_distance(name, other, context.temp_allocator); wrong < fewest do best, fewest = other, wrong
	}
	return fmt.tprintf(", did you mean '%s'?", best) if best != "" else ""
}
