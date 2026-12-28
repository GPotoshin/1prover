package main

import "core:flags"
import "core:fmt"
import "core:hash"
import "core:mem/virtual"
import "core:os"
import "core:path/filepath"
import "core:reflect"
import "core:slice"
import "core:strings"
import "core:time"

Options :: struct {
	file_name: string `args:"pos=0,required" usage:"An .odin or a .odin-prover file, or a directory to verify all of them in it and below. What they import is verified as far as they need it."`,
	overflow: [dynamic]string `usage:"Additional files or directories to verify in the same run."`,
	only: string `usage:"Verify only these procedures and lemmas, with commas between them. What they rely on is verified too."`,
	inferred: bool `usage:"Print the invariants that were found for loops, and not written down."`,
	hints: bool `usage:"Find the invariants, asserts, uses and labels that the proofs don't need."`,
	all: bool `usage:"List all procedures and lemmas of a directory, and not only what isn't proved."`,
	jobs: int `usage:"How many proofs run at the same time, half of the processor's cores without it."`,
	ieee: bool `usage:"Use IEEE 754 f32/f64 arithmetic with NaNs, infinities and signed zeros. Use the default mode for Real error bounds."`,
	budget: u32 `usage:"Milliseconds of combined solver work per full proof search (60000 by default, 0 to disable this limit)."`,
	seed: int `usage:"The proofs begin with other random numbers. One that only works with some of them could be lost by any change."`,
	no_cache: bool `usage:"Prove everything again, also what ~/.cache/odin-prover says is proved already."`,
	again: bool `usage:"Prove everything again like -no-cache, but begin with what has worked the last time."`,
	checks: bool `usage:"Print everything that had to be checked for the proofs, and how long each of it took."`,
	mutate: bool `usage:"Make small mistakes in the code, one at a time, and tell which ones nobody would notice because everything is still proved."`,
	assumptions: bool `usage:"Leave out every part of a requires, one at a time, and tell which ones the proofs don't need."`,
	states: bool `usage:"For what isn't proved also print a state that the clauses allow. The code may never get there."`,
	stable: int `usage:"Prove everything this many times with other random numbers, and tell which proofs don't always work or take a lot longer."`,
	ask: string `usage:"Is something always true at the start of a line? Like -ask:\"12: x > 0\", for one file."`,
	json: bool `usage:"Write the results as JSON, for an editor or another program."`,
	watch: bool `usage:"Do it again whenever a file changes. What is in the cache isn't listed."`,
	attempts: bool `usage:"Print which strategies were tried for the checks, and how long that took."`,
	times: bool `usage:"Print how long each part of the work takes."`,
	log_clauses: bool `usage:"Print the text of the @Verif comments and of the blocks in .odin-prover files."`,
	log_trees: bool `usage:"Print the syntax tree of every clause and pred."`,
	log_z3: bool `usage:"Print everything that Z3 is asked, in its own language."`,
	keep: bool `usage:"Write what is found out into odin-prover.cbor next to the code: what proves each theorem, and what is always true in its loops. It is read whenever it is there, and makes proofs faster on other computers and after changes."`,
	annotate: string `usage:"Write a copy of the code into this directory, with all invariants in it that were found."`,
	schemas: bool `usage:"Count what each schema for guesses and each strategy has achieved, and prove again without a schema what has used it."`,
	without: string `usage:"Do without some of the schemas and strategies, with commas between them. -without:? lists them."`,
	try: bool `usage:"Prove nothing, only run everything with thousands of inputs and show the ones that break a clause."`,
	record: string `usage:"Try every strategy for all that isn't easy, and write into this directory what each has achieved. For -train."`,
	train: string `usage:"Learn from what -record has written into this directory, which strategies and guesses are worth a try."`,
	blind: string `usage:"With -train: hide a part of the formulas from the network, to see what that is worth. It can be tree, names, types or numbers."`,
	no_ideas: bool `usage:"Don't look for invariants that nobody has written, if a proof fails."`,
	untrained: bool `usage:"Use the strategies and guesses in the order that is written down, and nothing that is learned."`,
	log_runs: bool `usage:"Print what Odin says about the library that the procedures run in, and keep it."`,
}

options := Options{budget = 60_000}

// Like in a compiler there is one part after the other, and only the proofs run at the same time.
main :: proc() {
	start_arenas()
	start_types()
	context.allocator = permanent_allocator
	human_out = os.stdout
	log_entry = add_log_entry()
	check_arguments()
	// -help writes to stdout, which must stay empty for -json. Say it on stderr instead.
	if asks_for_json() && asks_for_help() {
		flags.write_usage(os.to_stream(os.stderr), Options, filepath.base(os.args[0]), .Odin, .Never)
		os.exit(0)
	}
	flags.parse_or_exit(&options, os.args, .Odin)
	if options.json do human_out = os.stderr
	if options.without != "" do do_without(options.without)
	options.no_cache ||= options.without != "" || options.schemas
	inputs: [dynamic]string
	append(&inputs, options.file_name)
	append(&inputs, ..options.overflow[:])
	if len(inputs) > 1 && (options.ask != "" || options.annotate != "") {
		message := "-ask and -annotate each need a single input path"
		fmt.eprintln(message)
		if options.json do write_error_report(message)
		os.exit(1)
	}
	for path in inputs do if !os.exists(path) {
		names: [dynamic]string
		infos, _ := os.read_all_directory_by_path(directory_of(strings.trim_right(path, "/")), context.allocator)
		for info in infos do append(&names, info.name)
		message := fmt.aprintf("there is no file or directory %s%s", path, did_you_mean(filepath.base(strings.trim_right(path, "/")), names[:]))
		fmt.eprintln(message)
		// A program that reads JSON should get an answer even when the file isn't there.
		if options.json { options.file_name = path; write_error_report(message) }
		os.exit(1)
	}
	if !locate_collections(inputs[:]) {
		message := "the inputs use different collections directories"
		fmt.eprintln(message)
		if options.json do write_error_report(message)
		os.exit(1)
	}
	if options.train != "" {
		learn_choices()
		return
	}
	if options.record != "" do os.make_directory_all(options.record)
	load_network()
	start_log()
	if options.watch do watch(inputs[:])
	else do listen_to_interrupts()
	at_once := job_count()
	built_ins = add_proof_file("built_in.odin-prover", #load("built_in.odin-prover"))
	begin_section("find files")
	paths: [dynamic]string
	is_directory := false
	for path in inputs {
		if os.is_directory(path) {
			is_directory = true
			find_files(path, &paths)
		} else do append(&paths, path)
	}
	add_files_of_proofs(&paths)
	if len(paths) == 0 do log_line("there are no .odin or .odin-prover files in %s", options.file_name)
	begin_section("load files")
	statistics.print_names = is_directory || len(paths) > 1 || options.watch
	for path in paths {
		asked_files[absolute_path(path)] = true
		statistics.longest_path = min(max(statistics.longest_path, len(path)), 60)
	}
	finish_log_entry(log_entry)
	start_z3()
	for path in paths {
		directory, name := read_directory(directory_of(path)), ""
		for proofs in directory.proof_files do for file in directory.odin_files do if proofs.name == path && file.tree != nil && file.tree.pkg_name == proofs.package_name do name = proofs.package_name
		for file in directory.odin_files do if file.path == path && file.tree != nil do name = file.tree.pkg_name
		load_package(directory, name = name)
	}
	folder_of_runs()
	jobs: [dynamic]Theorem_Job
	start_tokens(at_once)
	if options.ask != "" {
		answer_question(at_once)
		if options.json do write_report()
		delete_runs()
		if has_failures() do os.exit(1)
		return
	}
	need_asked_ones(&jobs)
	begin_section("prove")
	run_theorem_jobs(&jobs, at_once, finish_job)
	if is_interrupted do end_after_interrupt(jobs[:])
	tool :: proc(is_wanted: bool, name: string, run: proc(at_once: int), at_once: int) {
		if !is_wanted do return
		begin_section(name)
		run(at_once)
	}
	tool(options.mutate, "make mistakes", find_weak_clauses, at_once)
	tool(options.assumptions, "leave out assumptions", find_needless_assumptions, at_once)
	if options.keep do keep_knowledge()
	if options.annotate != "" do write_annotated(options.annotate)
	tool(options.schemas, "try without schemas", find_useful_schemas, at_once)
	tool(options.stable > 0, "try other random numbers", find_unstable_proofs, at_once)
	tool(options.hints, "find needless hints", find_needless_hints, at_once)
	begin_section("clean the cache")
	delete_caches_without_file()
	log_entry = add_log_entry()
	log_statistics()
	if options.times do log_sections()
	finish_log_entry(log_entry)
	if options.json do write_report()
	delete_runs()
	if has_failures() do os.exit(1)
}

asks_for_json :: proc() -> bool {
	for arg in os.args[min(1, len(os.args)):] do if arg == "-json" || arg == "--json" || strings.has_prefix(arg, "-json:") do return true
	return false
}

asks_for_help :: proc() -> bool {
	for arg in os.args[min(1, len(os.args)):] do if arg == "-h" || arg == "-help" || arg == "--help" do return true
	return false
}

// What -help says is enough for most mistakes, but not for these.
check_arguments :: proc() {
	flag_names: [dynamic]string
	for field in reflect.struct_field_names(Options) do append(&flag_names, strings.replace_all(field, "_", "-") or_else field)
	for &arg in os.args[min(1, len(os.args)):] do if strings.has_prefix(arg, "-") {
		end := strings.index_any(arg, ":=")
		name := strings.trim_left(arg[:end] if end >= 0 else arg, "-")
		arg = "-help" if name == "h" else fmt.aprintf("-%s", strings.trim_left(arg, "-")) // --help
		field := reflect.struct_field_by_name(Options, strings.replace_all(name, "-", "_") or_else name)
		if name == "stable" && end < 0 do arg = "-stable:5"
		else if field.name == "" && name != "help" && name != "h" {
			fmt.eprintfln("there is no flag -%s%s -help lists all of them", name, did_you_mean(name, flag_names[:]) if did_you_mean(name, flag_names[:]) != "" else ",")
			os.exit(1)
		} else if field.type != nil && field.type.id == int && end < 0 {
			fmt.eprintfln("-%s needs a number, like -%s:4", name, name)
			os.exit(1)
		}
	}
}

watch :: proc(inputs: []string) {
	state_of_files :: proc(directory: string, is_deep: bool, state: ^u64) {
		infos, error := os.read_all_directory_by_path(directory, context.allocator)
		if error != nil do return
		for info in infos {
			if strings.has_prefix(info.name, ".") do continue
			if info.type == .Directory && is_deep do state_of_files(info.fullpath, true, state)
			if !is_source(info.name) do continue
			state^ = state^ * 31 + hash.fnv64a(transmute([]byte)info.fullpath)
			state^ = state^ * 31 + u64(time.time_to_unix_nano(info.modification_time)) + u64(info.size)
		}
	}
	arena: virtual.Arena
	context.allocator = virtual.arena_allocator(&arena)
	last: u64
	is_first := true
	for {
		state: u64
		for path in inputs {
			is_directory := os.is_directory(path)
			state_of_files(path if is_directory else directory_of(path), is_directory, &state)
		}
		free_all(context.allocator)
		if is_first || state != last {
			if !is_first do os.write_string(human_out, "\n-- a file has changed --\n")
			is_first, last = false, state
			process := copy_process()
			if process == 0 do return
			end_of(process)
		}
		time.sleep(200 * time.Millisecond)
	}
}

job_count :: proc() -> int { return options.jobs if options.jobs > 0 else max(os.get_processor_core_count() / 2, 1) }

add_files_of_proofs :: proc(paths: ^[dynamic]string) {
	asked := slice.clone(paths[:])
	clear(paths)
	known: map[string]bool
	add :: proc(paths: ^[dynamic]string, known: ^map[string]bool, path: string) {
		if !known[absolute_path(path)] do append(paths, path)
		known[absolute_path(path)] = true
	}
	for path in asked {
		if !strings.has_suffix(path, ".odin-prover") {
			add(paths, &known, path)
			continue
		}
		proofs := read_proof_file(path)
		if proofs == nil do continue
		is_collection := strings.has_prefix(absolute_path(path), collections_root)
		if proofs.package_name != "" || is_collection do add(paths, &known, path)
		if !is_collection do for block in proofs.blocks do if block.file_name != "" do add(paths, &known, block.file_name)
	}
	slice.sort(paths[:])
}

is_source :: proc(name: string) -> bool { return strings.has_suffix(name, ".odin") || strings.has_suffix(name, ".odin-prover") }

Section :: struct {
	name: string,
	start: time.Tick,
}

sections: [dynamic]Section

begin_section :: proc(name: string) { append(&sections, Section{name, time.tick_now()}) }

log_sections :: proc() {
	now := time.tick_now()
	for section, i in sections {
		end := sections[i+1].start if i + 1 < len(sections) else now
		log_line("%s: %s", section.name, show_time(time.tick_diff(section.start, end)))
	}
}

find_files :: proc(directory: string, files: ^[dynamic]string) {
	infos, error := os.read_all_directory_by_path(directory, context.allocator)
	if error != nil do log_line("failed reading the directory %s: %v", directory, error)
	for info in infos {
		if strings.has_prefix(info.name, ".") do continue
		path := fmt.aprintf("%s/%s", strings.trim_right(directory, "/"), info.name)
		if info.type == .Directory do find_files(path, files)
		else if is_source(info.name) && !os.is_directory(path) do append(files, path)
	}
}
