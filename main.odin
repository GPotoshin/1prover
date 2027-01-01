package main

import "core:fmt"
import "core:hash"
import "core:mem/virtual"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "core:time"

// Like in a compiler there is one part after the other, and only the proofs run at the same time.
main :: proc() {
	start_arenas() // gp: ok, reduces imports, and the types get a gigabyte of address space of their own
	start_types() // gp: ok, we need type system
	context.allocator = permanent_allocator
	human_out = os.stdout
	log_entry = add_log_entry()
	parse_arguments()
	inputs: [dynamic]string
	append(&inputs, options.file_name)
	append(&inputs, ..options.more_files[:])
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
	start_events()
	if options.watch do watch(inputs[:])
	else do listen_to_interrupts()
	at_once := job_count()
	built_ins = add_proof_file("built_in.1prover", #load("built_in.1prover"))
	begin_section("find files")
	paths: [dynamic]string
	is_directory := false
	for path in inputs {
		if os.is_directory(path) {
			is_directory = true
			find_files(path, &paths)
		} else {
			if !is_source(path) do input_error(fmt.aprintf("%s is no .odin and no .1prover file", path))
			append(&paths, path)
			named_files[absolute_path(path)] = true
		}
	}
	add_files_of_proofs(&paths)
	if len(paths) == 0 {
		tell_at(.Not_Verified, options.file_name, 0, "", "there are no .odin or .1prover files in it")
		statistics.broken += 1
	}
	begin_section("load files")
	statistics.print_names = is_directory || len(paths) > 1 || options.watch
	for path in paths {
		asked_files[absolute_path(path)] = true
		statistics.longest_path = min(max(statistics.longest_path, len(path)), 60)
	}
	finish_log_entry(log_entry)
	if options.ask == "" do begin_to_compile(paths[:], at_once)
	start_z3()
	for path in paths {
		directory, name := read_directory(directory_of(path)), ""
		for proofs in directory.proof_files do if absolute_path(proofs.name) == absolute_path(path) do name = proofs.package_name
		is_there := !strings.has_suffix(path, ".odin")
		for file in directory.odin_files do if absolute_path(file.path) == absolute_path(path) {
			is_there = true
			if file.tree != nil do name = file.tree.pkg_name
		}
		if !is_there do continue // it is for another system
		load_package(directory, name = name)
	}
	report_lonely_proofs(paths[:])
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
	report_the_compiler()
	log_entry = add_log_entry()
	log_statistics()
	if options.times do log_sections()
	finish_log_entry(log_entry)
	finish_run()
}

report_lonely_proofs :: proc(paths: []string) {
	begin_entry()
	for path in paths do if strings.has_suffix(path, ".1prover") {
		proofs, is_used := read_proof_file(path), false
		for pkg in packages do is_used ||= slice.contains(pkg.proof_files[:], proofs)
		if proofs == nil || is_used || proofs.package_name == "" do continue
		tell_at(.Not_Verified, path, 1, "", "it is about the package '%s', and there is none with this name next to it", proofs.package_name)
		statistics.broken += 1
	}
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

// What somebody has written on the command line is looked at even if it is for another system.
named_files: map[string]bool
given_files: map[string]bool // these and all in the given directories, but not the code that a proof file is about

add_files_of_proofs :: proc(paths: ^[dynamic]string) {
	asked := slice.clone(paths[:])
	clear(paths)
	known: map[string]bool
	add :: proc(paths: ^[dynamic]string, known: ^map[string]bool, path: string) {
		if !known[absolute_path(path)] do append(paths, path)
		known[absolute_path(path)] = true
	}
	for path in asked {
		given_files[absolute_path(path)] = true
		if !strings.has_suffix(path, ".1prover") {
			add(paths, &known, path)
			continue
		}
		proofs := read_proof_file(path)
		if proofs == nil do continue
		is_collection := strings.has_prefix(absolute_path(path), collections_root)
		if proofs.package_name != "" || is_collection do add(paths, &known, path)
		if !is_collection do for block in proofs.blocks do if block.file_name != "" {
			if os.exists(block.file_name) {
				add(paths, &known, block.file_name)
				continue
			}
			tell_at(.Not_Verified, path, block.line % OUTSIDE, block.target, "there is no file %s", block.file_name)
			statistics.broken += 1
		}
	}
	slice.sort(paths[:])
}

is_source :: proc(name: string) -> bool { return strings.has_suffix(name, ".odin") || strings.has_suffix(name, ".1prover") }

Section :: struct {
	name: string,
	start: time.Tick,
}

sections: [dynamic]Section

begin_section :: proc(name: string) {
	if last := len(sections) - 1; last >= 0 do add_event({phase = sections[last].name, theorem = "*"}, time.tick_since(sections[last].start))
	append(&sections, Section{name, time.tick_now()})
}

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
	if error != nil {
		tell_at(.Unreadable, directory, 0, "", "this directory can't be read: %v", error)
		statistics.unreadable += 1
	}
	for info in infos {
		if strings.has_prefix(info.name, ".") do continue
		path := path_in(directory, info.name)
		if info.type == .Directory do find_files(path, files)
		else if is_source(info.name) && !os.is_directory(path) do append(files, path)
	}
}
