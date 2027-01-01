package main

import "core:encoding/json"
import "core:os"
import "core:time"

/*
A TRACE FOR A PROGRAM

-save-trace:<file> writes a line of JSON for everything that takes time: a section of the whole run, the execution of a theorem, an attempt of
Z3, the runs of the code. All processes write into the same file, each line at once. 'process' and 'theorem' say who it was, 'checks' are the
numbers of the obligations within that theorem, and 'milliseconds' is the time until 'at', which is counted from the start for all of them.
*/

Event :: struct {
	at, milliseconds: f64,
	process: int,
	phase: string, // execute, attempt, runs, lemmas, or a section like 'load files'
	theorem, file: string,
	line: int,
	outcome: string,
	strategy: string `json:",omitempty"`,
	checks: []Event_Check `json:",omitempty"`,
}

Event_Check :: struct {
	number, line: int,
	kind, outcome: string,
}

events_file: ^os.File

start_events :: proc() {
	if options.events_file == "" do return
	file, error := os.open(options.events_file, {.Write, .Create, .Trunc, .Append})
	if error != nil do input_error("the file after -save-trace can't be written")
	events_file = file
}

add_event :: proc(event: Event, duration: time.Duration) {
	if events_file == nil do return
	event := event
	event.at = time.duration_milliseconds(time.tick_since(sections[0].start)) if len(sections) > 0 else 0
	event.milliseconds, event.process = time.duration_milliseconds(duration), process_id()
	if event.theorem == "" && verifier != nil && verifier.theorem != nil {
		theorem := verifier.theorem
		event.theorem, event.file, event.line = theorem.name, source_of(line_of(theorem)).path if source_of(line_of(theorem)) != nil else "", line_in_file(line_of(theorem))
	}
	text, error := json.marshal(event, allocator = context.temp_allocator)
	if error != nil do return
	line := make([]byte, len(text) + 1, context.temp_allocator)
	copy(line, text)
	line[len(text)] = '\n'
	os.write(events_file, line)
}
