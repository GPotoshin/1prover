package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

/*
FLAGS

Everything about a flag is in one line of FLAGS: how it is written, what it can be, and what it does. The help, the messages and the check of
what is given all come from there. A list has one purpose: -show reads what was found out, -trace tells what happens on the way, -audit asks for
more work, -disable leaves out a part of the search. An older spelling is only another name for one of these.
*/

Options :: struct {
	file_name: string,
	more_files: [dynamic]string,
	only, ask, annotate, record, train, blind, runs_directory, events_file: string,
	jobs, seed, stable: int,
	budget, timeout: u32, // in milliseconds and in seconds
	all, checks, states, times, invariants: bool, // -show
	attempts, log_clauses, log_trees, log_z3, log_runs: bool, // -trace
	mutate, assumptions, hints, schemas, fewer_invariants: bool, // -audit
	no_ideas, untrained: bool, // -disable, and what is in schemas.odin
	json, watch, try, keep, strict: bool,
	cache: Cache_Policy,
}

Cache_Policy :: enum { Reuse, Recheck, Refresh, Off, Read_Only }

reads_results :: proc() -> bool { return options.cache == .Reuse || options.cache == .Read_Only }
reads_cache :: proc() -> bool { return options.cache != .Refresh && options.cache != .Off }
writes_cache :: proc() -> bool { return options.cache != .Off && options.cache != .Read_Only }

options := Options{budget = 60_000}

Flag :: struct {
	name, value, help: string,
	is_advanced: bool,
	places: []Flag_Value, // of a list or a choice
	kind: Flag_Kind,
	place: rawptr,
}

Flag_Kind :: enum { Switch, Text, Names, Number, Milliseconds, Seconds, List, Choice }

Flag_Value :: struct {
	name, help: string,
	place: ^bool,
}

FLAGS := [?]Flag{
	{name = "only", value = "<names>", kind = .Names, place = &options.only, help = "Only these procedures and lemmas, and what they rely on."},
	{name = "ask", value = "\"<line>: <what>\"", kind = .Text, place = &options.ask, help = "Is this always true at the start of a line? Like -ask:\"12: x > 0\""},
	{name = "test", kind = .Switch, place = &options.try, help = "Run the code with generated inputs and prove nothing. Exit 0 only says that no run has broken anything."},
	{name = "watch", kind = .Switch, place = &options.watch, help = "Again whenever a file changes."},
	{name = "json", kind = .Switch, place = &options.json, help = "Write a report to stdout, and what a person reads to stderr."},
	{name = "strict", kind = .Switch, place = &options.strict, help = "Exit 1 if a proof has a condition: termination, floats without NaN, a procedure that it gets, an axiom, or something trusted."},
	{name = "show", value = "<list>", kind = .List, help = "More of what was found out:", places = {
		{"results", "each procedure and lemma, and not only what isn't proved", &options.all},
		{"checks", "everything that was shown", &options.checks},
		{"models", "a state that the clauses allow, for what isn't proved. The code may never get there", &options.states},
		{"timings", "how long each part of the work takes", &options.times},
		{"invariants", "the ones that nobody has written", &options.invariants},
	}},
	{name = "audit", value = "<list>", kind = .List, help = "Try more, after the proofs:", places = {
		{"mutations", "make small mistakes in the code. Which ones does no clause notice?", &options.mutate},
		{"requires", "leave out each part of a requires. Which ones does no proof need?", &options.assumptions},
		{"hints", "leave out invariants, asserts, uses and labels that no proof needs", &options.hints},
		{"strategies", "what each schema and strategy is worth", &options.schemas},
		{"minimize-invariants", "find as few invariants as possible that are enough", &options.fewer_invariants},
	}},
	{name = "cache", value = "<policy>", kind = .Choice, place = &options.cache, help = "What to do with the results from before:", places = {
		{name = "reuse", help = "believe them, and keep the new ones"},
		{name = "recheck", help = "prove everything again, but in the way that has worked"},
		{name = "refresh", help = "read nothing, and keep the new ones"},
		{name = "off", help = "read and write nothing"},
		{name = "read-only", help = "believe them, and write nothing"},
	}},
	{name = "jobs", value = "<n>", kind = .Number, place = &options.jobs, help = "So many solvers at the same time. 0 is half of the cores."},
	{name = "budget", value = "<time>", kind = .Milliseconds, place = &options.budget, help = "Work for one search, like 3s or 500ms. 60s if nothing is said, 0 for no limit."},
	{name = "timeout", value = "<time>", kind = .Seconds, place = &options.timeout, help = "Time for all proofs together, like 30s or 5m. Then what is there is reported, with exit 124."},
	{name = "trace", value = "<list>", kind = .List, is_advanced = true, help = "What happens on the way:", places = {
		{"search", "every strategy that was tried, and how long", &options.attempts},
		{"clauses", "the text of the @Verif comments", &options.log_clauses},
		{"ast", "the syntax tree of every clause", &options.log_trees},
		{"smt", "everything that Z3 is asked", &options.log_z3},
		{"runs", "what Odin says about the code for the runs", &options.log_runs},
	}},
	{name = "disable", value = "<list>", kind = .Names, is_advanced = true, help = "Leave out a part of the search. -help:disable lists them."},
	{name = "repeat", value = "<n>", kind = .Number, place = &options.stable, is_advanced = true, help = "Prove everything n more times with other random numbers. Which proofs don't always work?"},
	{name = "seed", value = "<n>", kind = .Number, place = &options.seed, is_advanced = true, help = "Other random numbers for the search."},
	{name = "annotate", value = "<dir>", kind = .Text, place = &options.annotate, is_advanced = true, help = "Write a copy of the code there, with all the invariants that were found."},
	{name = "save-knowledge", kind = .Switch, place = &options.keep, is_advanced = true, help = "Write 1prover.cbor next to the code: how everything was proved. It is read whenever it is there."},
	{name = "save-runs", value = "<dir>", kind = .Text, place = &options.runs_directory, is_advanced = true, help = "Keep the code of the runs there."},
	{name = "save-trace", value = "<file>", kind = .Text, place = &options.events_file, is_advanced = true, help = "A line of JSON for each attempt, run and section, with its time and what came out."},
	{name = "record-training", value = "<dir>", kind = .Text, place = &options.record, is_advanced = true, help = "Try every strategy, and write there what each has achieved."},
	{name = "train", value = "<dir>", kind = .Text, place = &options.train, is_advanced = true, help = "Learn from that which strategies are worth a try."},
	{name = "omit-feature", value = "<name>", kind = .Text, place = &options.blind, is_advanced = true, help = "With -train: hide tree, names, types or numbers from the network."},
	{name = "help", value = "[:advanced|:disable]", kind = .Text, help = "This, all flags, or everything that -disable can leave out."},
}

// Older spellings
@(rodata) ALIASES := [?][2]string{
	{"all", "show:results"}, {"checks", "show:checks"}, {"states", "show:models"}, {"times", "show:timings"}, {"inferred", "show:invariants audit:minimize-invariants"},
	{"attempts", "trace:search"}, {"log-clauses", "trace:clauses"}, {"log-trees", "trace:ast"}, {"log-z3", "trace:smt"}, {"log-runs", "trace:runs"},
	{"mutate", "audit:mutations"}, {"assumptions", "audit:requires"}, {"hints", "audit:hints"}, {"schemas", "audit:strategies"},
	{"no-ideas", "disable:invariant-retry"}, {"untrained", "disable:learned-order"}, {"no-cache", "cache:refresh"}, {"again", "cache:recheck"},
	{"stable", "repeat"}, {"without", "disable"}, {"try", "test"}, {"keep", "save-knowledge"}, {"record", "record-training"}, {"blind", "omit-feature"},
}

@(rodata) RETIRED := [?][2]string{
	{"ieee", "floats are verified with all their bits whenever that is needed. Leave -ieee away, and write #Real(...) in a clause for what is calculated exactly"},
	{"run", "give the file to 'odin run', or use -test to try the clauses with generated inputs"},
}

parse_arguments :: proc() {
	arguments := os.args[1:]
	for argument in arguments do options.json ||= argument == "-json" || argument == "--json" || argument == "-json:true"
	if options.json do human_out = os.stderr
	if len(arguments) == 0 {
		write_help(os.stderr, false)
		os.exit(1)
	}
	given: map[string]string
	for argument in arguments {
		if !strings.has_prefix(argument, "-") || argument == "-" {
			if options.file_name == "" do options.file_name = argument
			else do append(&options.more_files, argument)
			continue
		}
		text := strings.trim_left(argument, "-")
		end := strings.index_any(text, ":=")
		name, value, has_value := text if end < 0 else text[:end], "" if end < 0 else text[end+1:], end >= 0
		if name == "h" do name = "help"
		if name == "help" do show_help(value)
		name, _ = strings.replace_all(name, "_", "-")
		for retired in RETIRED do if retired[0] == name do input_error(fmt.aprintf("-%s isn't there anymore: %s", name, retired[1]))
		if name == "without" && value == "?" do show_help("disable")
		for alias in ALIASES do if alias[0] == name {
			if has_value && (value == "true" || value == "false") && strings.contains(alias[1], ":") {
				if value == "true" do has_value = false
				else do name = ""
			}
			if name == "" do break
			news := alias[1]
			for new in strings.split_iterator(&news, " ") {
				at := strings.index_byte(new, ':')
				set_flag(new if at < 0 else new[:at], value if at < 0 else new[at+1:], has_value || at >= 0, argument, &given)
			}
			name = ""
			break
		}
		if name != "" do set_flag(name, value, has_value, argument, &given)
	}
	if options.file_name == "" && options.train == "" do input_error("there is no file or directory to verify")
	check_combinations(given)
}

find_flag :: proc(name: string) -> ^Flag {
	for &flag in FLAGS do if flag.name == name do return &flag
	return nil
}

set_flag :: proc(name, value: string, has_value: bool, argument: string, given: ^map[string]string) {
	flag := find_flag(name)
	if flag == nil {
		names: [dynamic]string
		for known in FLAGS do append(&names, known.name)
		for alias in ALIASES do append(&names, alias[0])
		input_error(fmt.aprintf("unknown flag -%s%s", name, did_you_mean(name, names[:])))
	}
	if flag.kind != .Switch && value == "" && name != "repeat" do input_error(fmt.aprintf("-%s needs a value: -%s:%s", name, name, flag.value))
	if before, is_twice := given[name]; is_twice && before != value && flag.kind != .List && flag.kind != .Names {
		input_error(fmt.aprintf("%s contradicts -%s:%s, only one of them can count", argument, name, before))
	}
	given[name] = value
	bad :: proc(argument, expected: string) -> ! { input_error(fmt.aprintf("%s: this has to be %s", argument, expected)) }
	switch flag.kind {
	case .Switch:
		if has_value && value != "true" && value != "false" do bad(argument, fmt.aprintf("just -%s", name))
		(^bool)(flag.place)^ = value != "false"
	case .Text: (^string)(flag.place)^ = value
	case .Names:
		if name == "disable" {
			disable(value)
			break
		}
		names := (^string)(flag.place)
		names^ = value if names^ == "" else fmt.aprintf("%s,%s", names^, value)
	case .Number:
		number, ok := strconv.parse_int(value if value != "" else "5")
		if !ok || number < 0 do bad(argument, fmt.aprintf("a number from 0 on, like -%s:%d%s", name, 4, ", or -jobs:0 for half of the cores" if name == "jobs" else ""))
		(^int)(flag.place)^ = number
	case .Milliseconds, .Seconds:
		time, ok := milliseconds_in(value, 1 if flag.kind == .Milliseconds else 1000)
		if !ok do bad(argument, fmt.aprintf("a time like -%s:30s, -%s:500ms or -%s:2m", name, name, name))
		(^u32)(flag.place)^ = time if flag.kind == .Milliseconds else (time + 999) / 1000
	case .List:
		values := value
		search: for part in strings.split_iterator(&values, ",") {
			for one in flag.places do if one.name == strings.trim_space(part) {
				one.place^ = true
				continue search
			}
			bad(argument, one_of(flag^))
		}
	case .Choice:
		for one, i in flag.places do if one.name == value {
			(^Cache_Policy)(flag.place)^ = Cache_Policy(i)
			return
		}
		bad(argument, one_of(flag^))
	}
}

one_of :: proc(flag: Flag) -> string {
	names := make([]string, len(flag.places))
	for &name, i in names do name = flag.places[i].name
	return fmt.aprintf("one of %s", strings.join(names, ", "))
}

// 30s, 500ms, 2m, or a number in the unit that it always had
milliseconds_in :: proc(text: string, unit: int) -> (time: u32, ok: bool) {
	end := 0
	for end < len(text) && text[end] >= '0' && text[end] <= '9' do end += 1
	number := strconv.parse_int(text[:end], 10) or_return
	unit := unit
	switch text[end:] {
	case "":
	case "ms": unit = 1
	case "s":  unit = 1000
	case "m":  unit = 60_000
	case: return
	}
	if number > int(max(u32)) / unit do return
	return u32(number * unit), true
}

// What can't work together is refused before any work, and not silently left out.
check_combinations :: proc(given: map[string]string) {
	refuse :: proc(given: map[string]string, a, b, why: string) {
		value, is_there := given[a]
		_, is_other := given[b]
		if is_there && is_other do input_error(fmt.aprintf("-%s%s and -%s don't go together: %s", a, fmt.tprintf(":%s", value) if value != "" else "", b, why))
	}
	for other in ([]string{"ask", "audit", "repeat", "save-knowledge", "annotate", "record-training", "strict"}) do refuse(given, other, "test", "a test proves nothing")
	for other in ([]string{"audit", "repeat", "save-knowledge", "annotate", "record-training", "watch"}) do refuse(given, other, "ask", "a question is about one line")
	if options.try && without_examples do input_error("-disable:examples and -test don't go together: a test is nothing else than examples")
	if options.blind != "" && options.train == "" do input_error("-omit-feature only means something with -train")
	if options.blind != "" && !slice.contains([]string{"tree", "names", "types", "numbers"}, options.blind) do input_error("-omit-feature has to be one of tree, names, types, numbers")
	// Whoever wants another search wants no result from before, and its results shouldn't be the ones of the next run.
	if "cache" in given do return
	for name in ([]string{"disable", "seed", "repeat"}) do if name in given && options.cache == .Reuse {
		options.cache = .Refresh if name == "disable" else .Off if name == "seed" else .Reuse
		if options.cache != .Reuse do say_human_line("cache: %s, because of -%s", "nothing is read" if options.cache == .Refresh else "off", name)
	}
	if options.schemas do options.cache = .Refresh
}

show_help :: proc(about: string) -> ! {
	switch about {
	case "disable":
		fmt.println("What -disable can leave out, with commas between them:\n  invariant-retry          no second try with invariants that nobody has written\n  learned-order            strategies in the order that is written down")
		fmt.println(list_of_schemas())
	case "", "true", "advanced": write_help(os.stdout, about == "advanced")
	case: input_error("-help has to be one of advanced, disable, or nothing")
	}
	os.exit(0)
}

write_help :: proc(to: ^os.File, is_advanced: bool) {
	fmt.fprintln(to, "1prover <files and directories> [-flag:value ...]\n\nIt proves the clauses in the @Verif comments of Odin code, and in .1prover files. What is imported is verified as far as it is needed.\n")
	for flag in FLAGS do if is_advanced || !flag.is_advanced {
		text := fmt.tprintf("-%s%s%s", flag.name, "" if flag.value == "" || strings.has_prefix(flag.value, "[") else ":", flag.value)
		fmt.fprintfln(to, "  %-26s %s", text, flag.help)
		for one in flag.places do fmt.fprintfln(to, "      %-22s %s", one.name, one.help)
	}
	fmt.fprintln(to, "\n  1prover main.odin\n  1prover src -only:binary_search -show:results,checks\n  1prover main.odin -ask:\"25: i < len(a)\"")
	if !is_advanced {
		fmt.fprintln(to, "\n-help:advanced has everything")
		return
	}
	fmt.fprintln(to, "\nOlder spellings:")
	for alias in ALIASES {
		new, _ := strings.replace_all(alias[1], " ", " -")
		fmt.fprintfln(to, "  -%-20s -%s", alias[0], new)
	}
	fmt.fprintln(to, "\nexit 0: everything is proved. 1: something isn't. 2: only termination is open. 124: the timeout. 130: interrupted")
}
