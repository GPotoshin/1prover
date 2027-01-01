package main

import "core:fmt"
import "core:strings"

/*
MESSAGES

What is found out about the code is a Message: its kind, its place, whose it is, what it says, and the details below it. The process that
finds it sends it as it is, the cache keeps it, and only at the end somebody makes it into text or into JSON. So a program that reads the
report gets what was known here, and a path with a ':' in it or another word in a sentence changes nothing.
*/

Message_Kind :: enum u8 {
	Text, // lines that are only for a person
	Wrong, Not_Proved, Blocked, Stopped, Not_Verified, Unsupported, Not_Compiling, Unreadable,
	Note, Found, Not_Tried, Not_Needed, Not_Noticed, Unstable, Yes,
}

@(rodata) KIND_NAMES := [Message_Kind]string{
	.Text = "", .Wrong = "WRONG", .Not_Proved = "NOT PROVED", .Blocked = "BLOCKED", .Stopped = "STOPPED", .Not_Verified = "NOT VERIFIED", .Unsupported = "NOT VERIFIED",
	.Not_Compiling = "DOESN'T COMPILE", .Unreadable = "FAILED PARSING", .Note = "NOTE", .Found = "FOUND", .Not_Tried = "NOT TRIED",
	.Not_Needed = "NOT NEEDED", .Not_Noticed = "NOT NOTICED", .Unstable = "UNSTABLE", .Yes = "YES",
}

Message :: struct {
	kind: Message_Kind,
	file: string, // empty in the cache: then it is the one of its theorem
	line: int, // or 0
	theorem: string,
	text: string,
	code: string, // the line itself
	details: [dynamic]string,
	goal: Goal, // what it is about, if that is one
	evidence: Evidence,
}

// What has really happened in a run
Evidence :: struct {
	input, result, state: string,
	round: int, // of a loop, from 1, or 0 before it, or -1
}

is_failure :: proc(kind: Message_Kind) -> bool { return kind >= .Wrong && kind <= .Unreadable }

file_of_line :: proc(line: int) -> (file: string, number: int) {
	if line >= OUTSIDE do return proof_files[line / OUTSIDE - 1].name, line % OUTSIDE
	source := source_of(line)
	return verifier.path if source == nil else source.path, line_in_file(line)
}

// The details that follow belong to it.
tell :: proc(kind: Message_Kind, line: int, owner: string, format: string, arguments: ..any) -> ^Message {
	file, number := file_of_line(line)
	return tell_at(kind, file, number, owner, format, ..arguments)
}

tell_at :: proc(kind: Message_Kind, file: string, line: int, owner: string, format: string, arguments: ..any) -> ^Message {
	finish_text(log_entry)
	context.allocator = permanent_allocator
	append(&log_entry.messages, Message{kind = kind, file = strings.clone(file), line = line, theorem = strings.clone(owner), text = without_marks(fmt.aprintf(format, ..arguments)), evidence = {round = -1}})
	return &log_entry.messages[len(log_entry.messages)-1]
}

last_message :: proc() -> ^Message {
	if strings.builder_len(log_entry.open) > 0 || len(log_entry.messages) == 0 do return nil
	last := &log_entry.messages[len(log_entry.messages)-1]
	return last if last.kind != .Text else nil
}

detail :: proc(format: string, arguments: ..any) {
	message := last_message()
	if message == nil {
		log("  ")
		log_line(format, ..arguments)
		return
	}
	context.allocator = permanent_allocator
	if message.details == nil do message.details = make([dynamic]string)
	append(&message.details, fmt.aprintf(format, ..arguments))
}

show_code :: proc(line: int) {
	if message := last_message(); message != nil && line < OUTSIDE && verifier.file != nil do message.code = strings.clone(code_on_line(line), permanent_allocator)
}

code_on_line :: proc(line: int) -> string {
	source := verifier.file.src
	for _ in 1..<line {
		end := strings.index_byte(source, '\n')
		if end < 0 do return ""
		source = source[end+1:]
	}
	if end := strings.index_byte(source, '\n'); end >= 0 do source = source[:end]
	return strings.trim_space(source)
}

finish_text :: proc(entry: ^Log_Entry) {
	if strings.builder_len(entry.open) == 0 do return
	append(&entry.messages, Message{kind = .Text, text = strings.clone(strings.to_string(entry.open), permanent_allocator)})
	strings.builder_reset(&entry.open)
}

add_messages :: proc(entry: ^Log_Entry, messages: []Message) {
	finish_text(entry)
	append(&entry.messages, ..messages)
}

all_messages :: proc() -> []Message {
	finish_text(log_entry)
	return log_entry.messages[:]
}

forget_messages :: proc(entry: ^Log_Entry) {
	strings.builder_reset(&entry.open)
	clear(&entry.messages)
}

// Takes back what was said since then.
position_in_log :: proc() -> int {
	finish_text(log_entry)
	return len(log_entry.messages)
}

take_messages :: proc(position: int) -> (taken: []Message) {
	finish_text(log_entry)
	taken = make([]Message, len(log_entry.messages) - position)
	copy(taken, log_entry.messages[position:])
	resize(&log_entry.messages, position)
	return
}

write_message :: proc(b: ^strings.Builder, message: Message) {
	if message.kind == .Text {
		strings.write_string(b, message.text)
		return
	}
	COLORS := #partial [Message_Kind]Color{.Note = .Yellow, .Stopped = .Yellow, .Not_Tried = .Yellow, .Not_Needed = .Yellow, .Not_Noticed = .Yellow, .Unstable = .Yellow, .Found = .Green, .Yes = .Green}
	strings.write_string(b, message.file)
	if message.line > 0 do fmt.sbprintf(b, ":%d", message.line)
	fmt.sbprintf(b, ": %s", paint(KIND_NAMES[message.kind], COLORS[message.kind] if message.kind >= .Note || message.kind == .Stopped else .Red))
	if message.theorem != "" do fmt.sbprintf(b, " in %s", message.theorem)
	fmt.sbprintf(b, ": %s\n", message.text)
	if message.code != "" do fmt.sbprintf(b, "%s\n", paint(fmt.tprintf("  %5d | %s", message.line, message.code), .Dim))
	for line in message.details do fmt.sbprintf(b, "  %s\n", line)
}

text_of_messages :: proc(messages: []Message) -> string {
	b := strings.builder_make()
	for message in messages do write_message(&b, message)
	return strings.to_string(b)
}
