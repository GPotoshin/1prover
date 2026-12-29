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
	all: bool `usage:"List individual results, including conditions on proofs."`,
	jobs: int `usage:"Concurrent solver slots. Default 0 selects half the CPU cores, at least one."`,
	ieee: bool `usage:"Use IEEE 754 f32/f64 arithmetic with NaNs, infinities and signed zeros. Use the default mode for Real error bounds."`,
	budget: u32 `usage:"Solver work in ms per full search. A proposition can need several searches. Default 60000, 0 disables the budget."`,
	timeout: u32 `usage:"Wall-clock seconds for the proof phase, plus worker cleanup. Default 0 disables the deadline. Returns partial results and exit 124."`,
	seed: int `usage:"Set the proof search seed. Use -stable to repeat with different seeds."`,
	no_cache: bool `usage:"Ignore cached results and strategies for this run."`,
	again: bool `usage:"Recheck cached results using the previous proof strategies first."`,
	checks: bool `usage:"Print everything that had to be checked for the proofs, and how long each of it took."`,
	mutate: bool `usage:"Make small mistakes in the code, one at a time, and tell which ones nobody would notice because everything is still proved."`,
	assumptions: bool `usage:"Leave out every part of a requires, one at a time, and tell which ones the proofs don't need."`,
	states: bool `usage:"For what isn't proved also print a state that the clauses allow. The code may never get there."`,
	stable: int `usage:"Prove everything this many times with other random numbers, and tell which proofs don't always work or take a lot longer."`,
	ask: string `usage:"Is something always true at the start of a line? Like -ask:\"12: x > 0\", for one file."`,
	json: bool `usage:"Write JSON to stdout and diagnostics to stderr. Check exit_code and interrupted before using the results."`,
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
	try: bool `usage:"Test generated inputs without proof. A counterexample returns exit 1. Exit 0 does not establish correctness."`,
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
	start_arenas() // gp: ok, reduces imports, and the types get a gigabyte of address space of their own
	start_types() // gp: ok, we need type system
	context.allocator = permanent_allocator
	human_out = os.stdout
	log_entry = add_log_entry()
	parse_arguments()
	if options.json do human_out = os.stderr
	if options.without != "" do do_without(options.without)
	options.no_cache ||= options.without != "" || options.schemas
	inputs: [dynamic]string
	append(&inputs, options.file_name)
	append(&inputs, ..options.overflow[:])
	if len(inputs) > 1 && (options.ask != "" || options.annotate != "") do input_error("-ask and -annotate each need a single input path")
	for path in inputs do if !os.exists(path) {
		names: [dynamic]string
		infos, _ := os.read_all_directory_by_path(directory_of(strings.trim_right(path, "/")), context.allocator)
		for info in infos do append(&names, info.name)
		options.file_name = path
		input_error(fmt.aprintf("there is no file or directory %s%s", path, did_you_mean(filepath.base(strings.trim_right(path, "/")), names[:])))
	}
	if !locate_collections(inputs[:]) do input_error("the inputs use different collections directories")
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
		finish_run()
		return
	}
	need_asked_ones(&jobs)
	begin_section("prove")
	began_at = time.tick_now() // -timeout counts from here, also for each round of -watch
	run_theorem_jobs(&jobs, at_once, finish_job)
	if is_interrupted do end_after_interrupt()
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
	finish_run()
}

finish_run :: proc() {
	if options.json do write_report()
	delete_runs()
	if code := exit_status(); code != 0 do os.exit(code)
}

input_error :: proc(message: string) -> ! {
	fmt.eprintln(message)
	if options.json do write_error_report(message)
	os.exit(1)
}

parse_arguments :: proc() {
	args := os.args[1:]
	name := filepath.base(os.args[0])
	help, wants_json := false, false
	for &arg in args do if strings.has_prefix(arg, "-") {
		if strings.has_prefix(arg, "--") do arg = arg[1:]
		if arg == "-h" do arg = "-help"
		if arg == "-stable" do arg = "-stable:5"
		help ||= arg == "-help"
		wants_json ||= arg == "-json" || arg == "-json:true" || arg == "-json=true"
	}
	if help || len(args) == 0 {
		flags.write_usage(os.to_stream(os.stderr if wants_json || !help else os.stdout), Options, name, .Odin, .Never)
		os.exit(0 if help else 1)
	}
	if error := flags.parse(&options, args); error != nil {
		options.json = wants_json
		names: [dynamic]string
		for field in reflect.struct_field_names(Options) do append(&names, strings.replace_all(field, "_", "-") or_else field)
		for arg in args do if strings.has_prefix(arg, "-") {
			end := strings.index_any(arg, ":=")
			key := arg[1:end] if end >= 0 else arg[1:]
			field := reflect.struct_field_by_name(Options, strings.replace_all(key, "-", "_") or_else key)
			if end < 0 && field.type != nil && (field.type.id == int || field.type.id == u32) do input_error(fmt.aprintf("-%s needs a number, for example -%s:4", key, key))
			if !slice.contains(names[:], key) do input_error(fmt.aprintf("unknown flag -%s%s", key, did_you_mean(key, names[:])))
		}
		flags.print_errors(Options, error, name)
		input_error("invalid arguments. Use -help to see accepted values")
	}
	if options.jobs < 0 do input_error("-jobs must be positive or 0 for automatic selection")
	if options.stable < 0 do input_error("-stable needs a positive repetition count or 0 to disable it")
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
	// Everything the types took, which is one array in the arena, see arena.odin.
	log_line("types: %d in the arena, %d KB of the %d MB it has", len(types_in_arena()), virtual.arena_total_used(&types_arena) / 1024, TYPE_ARENA_BYTES >> 20)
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
