package main

import "core:encoding/cbor"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strconv"
import "core:strings"

/*
1prover only looks at what some clause needs, so it would never notice 'y: No_Such_Type' anywhere else. If all of it is a program, nobody
knows better than Odin: 'odin check' needs about 50 ms for a package, and runs next to the proofs. What has passed isn't checked again until
something in it or in what it imports changes.
*/

Compiler_Check :: struct {
	directory: ^Directory,
	hash: string,
	files: [dynamic]string, // the ones that somebody has asked for
	output: string,
}

Compiler_Answer :: struct { check: int, output: string }

compiler_checks: [dynamic]Compiler_Check
compiler_workers: [dynamic]struct { process: Process, pipe: Pipe }

begin_to_compile :: proc(paths: []string, at_once: int) {
	of_directory: map[string]int
	for path in paths do if strings.has_suffix(path, ".odin") {
		here := absolute_path(directory_of(path))
		if strings.has_prefix(here, ODIN_ROOT) || strings.has_prefix(here, collections_root) do continue
		if here not_in of_directory {
			directory := read_directory(directory_of(path))
			of_directory[here] = len(compiler_checks)
			append(&compiler_checks, Compiler_Check{directory = directory, hash = hash_of_all(directory)})
		}
		check := &compiler_checks[of_directory[here]]
		for file in check.directory.odin_files do if file.path == path do append(&check.files, path)
	}
	#reverse for check, i in compiler_checks do if check.hash == "" || len(check.files) == 0 || has_compiled(check) do ordered_remove(&compiler_checks, i)
	folder_of_runs()
	count := min(at_once, len(compiler_checks))
	for worker in 0..<count {
		process, pipe := start_process()
		if process != 0 {
			append(&compiler_workers, struct { process: Process, pipe: Pipe }{process, pipe})
			continue
		}
		answers: [dynamic]Compiler_Answer
		for i := worker; i < len(compiler_checks) && !is_interrupted; i += count do append(&answers, Compiler_Answer{i, ask_the_compiler(compiler_checks[i])})
		if encoded, error := cbor.marshal(answers[:]); error == nil do write_all(pipe, encoded)
		end_now()
	}
}

ask_the_compiler :: proc(check: Compiler_Check) -> string {
	odin := fmt.aprintf("%s/odin", strings.trim_right(ODIN_ROOT, "/"))
	output, end := execute({odin, "check", check.directory.path, "-no-entry-point", "-terse-errors", "-max-error-count:100"}, 60)
	if end == .Done do return ""
	if end == .Too_Long do return NOT_ASKED
	if !strings.contains(output, "Redeclaration of") && !strings.contains(output, "Different package name") do return output
	// Then every file is a program of its own. What one of them uses from another one is all right, but Odin can't find it.
	all: strings.Builder
	for file in check.files {
		output, end = execute({odin, "check", file, "-file", "-no-entry-point", "-terse-errors", "-max-error-count:100"}, 60)
		if end == .Stopped && !strings.contains(output, "Undeclared name") do strings.write_string(&all, output)
	}
	return strings.to_string(all)
}

NOT_ASKED :: "nobody knows"

// With all the files that Odin reads for it, and with the compiler itself. Empty if one of them can't be read, that is a message of its own.
hash_of_all :: proc(directory: ^Directory) -> string {
	add :: proc(directory: ^Directory, seen: ^map[string]bool, text: ^strings.Builder) -> (ok: bool) {
		absolute := absolute_path(directory.path)
		if seen[absolute] do return true
		seen[absolute] = true
		for file in directory.odin_files {
			if file.tree == nil do return false
			fmt.sbprintf(text, "%s %s\n", file.path, hash_of(file.tree.src))
			for declared in file.tree.imports {
				path := strings.trim(declared.relpath.text, "\"`")
				if strings.contains(path, ":") do continue
				other, error := filepath.clean(fmt.tprintf("%s/%s", directory.path, path), context.allocator)
				if error == nil do add(read_directory(other), seen, text) or_return
			}
		}
		return true
	}
	text: strings.Builder
	seen: map[string]bool
	if !add(directory, &seen, &text) do return ""
	if info, error := os.stat(fmt.tprintf("%s/odin", strings.trim_right(ODIN_ROOT, "/")), context.allocator); error == nil do fmt.sbprint(&text, info.modification_time)
	return hash_of(strings.to_string(text))
}

COMPILED :: ".compiles"

path_of_compiled :: proc(check: Compiler_Check) -> string {
	folder := cache_folder()
	return fmt.aprintf("%s/%s%s", folder, hash_of(absolute_path(check.directory.path)), COMPILED) if folder != "" else ""
}

has_compiled :: proc(check: Compiler_Check) -> bool {
	if !reads_cache() do return false
	known, error := os.read_entire_file(path_of_compiled(check), context.temp_allocator)
	return error == nil && string(known) == check.hash
}

report_the_compiler :: proc() {
	for worker in compiler_workers {
		received: [dynamic]byte
		for read_more(worker.pipe, &received) {}
		close_pipe(worker.pipe)
		end_of(worker.process)
		answers: []Compiler_Answer
		if cbor.unmarshal(received[:], &answers) != nil do continue
		for answer in answers do report_compilation(compiler_checks[answer.check], answer.output)
	}
	clear(&compiler_workers)
	clear(&compiler_checks)
}

MOST_ERRORS :: 5

// path(line:column) Error: message
report_compilation :: proc(check: Compiler_Check, output: string) {
	if output == "" {
		if path := path_of_compiled(check); path != "" && writes_cache() do _ = os.write_entire_file(path, check.hash)
		return
	}
	// Which collections there are is only said on a command line that 1prover doesn't know.
	if output == NOT_ASKED || strings.contains(output, "library collection") do return
	begin_entry()
	output, count := output, 0
	for line in strings.split_lines_iterator(&output) {
		at := strings.index(line, "Error: ")
		open := strings.last_index_byte(line[:at], '(') if at > 0 else -1
		if open < 0 do continue
		count += 1
		if count > MOST_ERRORS do continue
		rest := line[open+1:]
		number, _ := strconv.parse_int(strings.split_iterator(&rest, ":") or_else "")
		file := line[:open]
		if absolute_path(directory_of(file)) == absolute_path(check.directory.path) do for known in check.directory.odin_files do if filepath.base(known.path) == filepath.base(file) do file = known.path
		tell_at(.Not_Compiling, file, number, "", "%s", strings.trim_space(line[at + len("Error: "):]))
	}
	if count == 0 do return
	if count > MOST_ERRORS do detail("and %d more, see 'odin check %s -no-entry-point'", count - MOST_ERRORS, check.directory.path)
	detail("as long as this doesn't compile, nothing that is proved about it counts")
	statistics.not_compiling += 1
}
