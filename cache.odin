package main

import "base:runtime"
import "core:encoding/cbor"
import "core:fmt"
import "core:odin/ast"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:time"

/*
For every package there is a file in ~/.cache/odin-prover with what is known about its theorems, as cbor. Each has two hashes:

	code_hash    finds it, also after the procedure got another name. Then how it was proved is a good start for the next proof.
	certificate  has everything that the result can depend on: the code and the clauses, those of everything whose name is in there and
	             so on, and when odin-prover was built. Only if it is the same then the result still counts. If what it calls is proved is
	             checked every time.

What isn't proved is in there with its message, or the same few seconds would be lost each time.
*/
CACHE_FORMAT :: 12

Cache_File :: struct {
	format: int,
	file: string,
	theorems: map[string]Cached_Theorem, // by the name of the procedure, or "lemma name"
	places: map[string][]string, // the lines around the code of a block in a .odin-prover file, see find_line()
}

Cached_Theorem :: struct {
	location, code_hash: string,
	statements: []Statement,
	certificate: string,
	failure: string, // the message, if it isn't proved
	length: int, // in lines, see move_message()
	uses, together, axioms: []string,
	may_not_end, has_floats, is_wrong: bool,
	endings: []Way_To_End,
	how: How,
}

Statement :: struct {
	text, location: string,
	code_location: string, // what it is about, for a loop or an assert that is the line, empty for a lemma
	code_hash: string,
}

Cache :: struct {
	allocator: runtime.Allocator,
	path, file: string,
	old: Cache_File,
	known: Knowledge,
	tokens: []Code_Token,
	base: string,
	sources: [dynamic]Source,
	by_name: map[string][dynamic]int,
	hashes: map[string]string,
	saved: time.Tick,
}

Source :: struct {
	name: string,
	file: ^Source_File,
	is_only_here: bool,
	hash: string,
	names: map[string]bool,
}

path_of_cache :: proc(folder, file: string) -> string {
	return fmt.aprintf("%s/%s-%s.cbor", folder, filepath.stem(file), hash_of(file)[:16])
}

has_cache :: proc(key: string) -> bool { folder := cache_folder(); return folder != "" && os.exists(path_of_cache(folder, key)) }

open_cache :: proc(use_old: bool) {
	cache := &verifier.cache
	cache.allocator = context.allocator
	cache.tokens = code_tokens(verifier.file)
	collect_sources()
	if use_old do cache.known = read_knowledge(verifier.path)
	folder := cache_folder()
	if folder == "" do return
	cache.file = verifier.key
	cache.path = path_of_cache(folder, cache.file)
	if !use_old do return
	old, _ := read_cache_file(cache.path)
	if old.file == cache.file do cache.old = old
}

add_lemmas_from_cache :: proc(pkg: ^Package) {
	names: [dynamic]string
	for name in pkg.verifier.cache.old.theorems do if strings.has_prefix(name, "lemma (") do append(&names, name[len("lemma "):])
	slice.sort(names[:])
	for name in names {
		at := strings.last_index_byte(name, '@')
		line := 0
		for theorem in pkg.verifier.all do if filepath.stem(source_of(line_of(theorem)).path) == name[at+1:] do line = line_of(theorem)
		if at > 0 && line > 0 do add_found_lemma(pkg, name[:at], line)
	}
}

cache_name :: proc(theorem: ^Theorem) -> string { return theorem.key if theorem.lemma == nil else fmt.aprintf("lemma %s", theorem.key) }

find_in_cache :: proc(theorem: ^Theorem) -> bool {
	if theorem.lemma == nil {
		if !theorem.supported || theorem.is_outdated || theorem.spec.broken do return false
		for _, spec in theorem.loops do if spec.broken do return false
	}
	cached, found := verifier.cache.old.theorems[cache_name(theorem)]
	if !found && theorem.lemma == nil {
		hash := hash_of_body(theorem)
		for _, other in verifier.cache.old.theorems do if other.code_hash == hash do cached, found = other, true
	}
	if found do theorem.how = cached.how
	if known, is_known := find_knowledge(theorem); is_known && len(theorem.how.steps) == 0 do theorem.how = without_questions(known.how)
	if !found || cached.certificate != (certificate(theorem) if cached.failure == "" else certificate_of_failure(theorem)) || options.again || options.keep || options.annotate != "" do return false
	if options.inferred && len(cached.how.invariants) > 0 do return false
	if cached.failure != "" {
		if options.attempts || options.checks || options.states || options.inferred || !have_places(theorem, cached) do return false
		log("%s", moved_message(theorem, cached))
		theorem.state, theorem.is_wrong, theorem.is_failure_in_cache = .Not_Proved, cached.is_wrong, true
		return true
	}
	if !take_dependencies(theorem, cached.uses, cached.together, cached.axioms, cached.may_not_end) do return false
	theorem.has_floats, theorem.endings = cached.has_floats, cached.endings
	theorem.state = .In_Cache
	return true
}

// Without the name of the procedure
hash_of_body :: proc(theorem: ^Theorem) -> string { return hash_of_code(verifier.cache.tokens, theorem.lit.pos.offset, theorem.lit.end.offset) }

// Any lemma could have helped.
certificate_of_failure :: proc(theorem: ^Theorem) -> string {
	texts: [dynamic]string
	append(&texts, certificate(theorem))
	for lemma in verifier.lemma_theorems do append(&texts, lemma.lemma.text)
	return hash_of(..texts[:])
}

// The lines in a .odin-prover file aren't moved.
have_places :: proc(theorem: ^Theorem, cached: Cached_Theorem) -> bool {
	if !strings.contains(cached.failure, ".odin-prover:") do return true
	now := statements_of(theorem)
	if len(now) != len(cached.statements) do return false
	for statement, i in now do if statement.location != cached.statements[i].location do return false
	return true
}

// The path and the lines in a message are the ones of now, although the code above it may have changed since.
moved_message :: proc(theorem: ^Theorem, cached: Cached_Theorem) -> string {
	number_after :: proc(text: string) -> (value, length: int) {
		for length < len(text) && text[length] >= '0' && text[length] <= '9' do length += 1
		value, _ = strconv.parse_int(text[:length], 10)
		return
	}
	before, _ := strconv.parse_int(cached.location[strings.last_index_byte(cached.location, ':')+1:], 10)
	now := line_in_file(line_of(theorem))
	first := before // its clauses are above it
	for statement in cached.statements do if at := strings.last_index_byte(statement.location, ':'); statement.location[:at] == cached.location[:strings.last_index_byte(cached.location, ':')] {
		line, _ := strconv.parse_int(statement.location[at+1:], 10)
		first = min(first, line)
	}
	builder := strings.builder_make()
	text := cached.failure
	for i := 0; i < len(text); {
		is_path := text[i] == PATH_IN_MESSAGE
		if is_path do fmt.sbprint(&builder, source_of(line_of(theorem)).path)
		prefix := "line " if strings.has_prefix(text[i:], "line ") else ":" if is_path && i + 1 < len(text) && text[i+1] == ':' else "\n" if text[i] == '\n' else ""
		if is_path do i += 1
		if prefix != "" {
			strings.write_string(&builder, prefix)
			i += len(prefix)
			for prefix == "\n" && i < len(text) && text[i] == ' ' {
				strings.write_byte(&builder, ' ')
				i += 1
			}
			value, length := number_after(text[i:])
			is_moved := length > 0 && value >= first && value <= before + cached.length && (prefix != "\n" || strings.has_prefix(text[i+length:], " | "))
			if is_moved do fmt.sbprint(&builder, value - before + now)
			else do strings.write_string(&builder, text[i:i+length])
			i += length
		} else if !is_path {
			strings.write_byte(&builder, text[i])
			i += 1
		}
	}
	message := strings.to_string(builder)
	for kind in ([]string{"WRONG", "NOT PROVED"}) do message = strings.replace_all(message, fmt.tprintf(" %s in ", kind), fmt.tprintf(" %s in ", paint(kind, .Red))) or_else message
	return message
}

PATH_IN_MESSAGE :: '\x01'

message_for_cache :: proc(theorem: ^Theorem) -> string {
	text := strings.to_string(theorem.entry.text)
	if source := source_of(line_of(theorem)); source != nil do text, _ = strings.replace_all(text, fmt.tprintf("%s:", source.path), "\x01:")
	builder := strings.builder_make()
	for i := 0; i < len(text); i += 1 {
		if text[i] == '\x1b' do i += strings.index_byte(text[i:], 'm') // a color
		else do strings.write_byte(&builder, text[i])
	}
	return strings.to_string(builder)
}

places_in_cache :: proc() -> map[string][]string {
	@(static) known: map[string]map[string][]string
	path := path_of_cache(cache_folder(), verifier.key)
	if path not_in known {
		context.allocator = permanent_allocator
		cache, _ := read_cache_file(path)
		known[strings.clone(path)] = cache.places
	}
	return known[path]
}

take_dependencies :: proc(theorem: ^Theorem, uses, together, axiom_names: []string, may_not_end: bool) -> bool {
	calls, members: [dynamic]^Theorem
	append(&calls, ..theorem.calls[:])
	for list, i in ([2][]string{uses, together}) do for name in list {
		name, is_found, hash := strings.partition(name, "#")
		used: ^Theorem
		for list in ([2][]^Theorem{verifier.lemma_theorems, verifier.procs}) do for other in list do if cache_name(other) == name do used = other
		if used == nil do return false
		if is_found != "" { // it isn't in the text of the proof, so certificate() doesn't know about it
			if hash != certificate(used) || i == 0 && (used == theorem || used.needs[theorem]) do return false
			if i == 0 do theorem.found[used] = true
			else do append(&members, used)
		}
		if used != theorem do add_once(&calls, used)
	}
	theorem.together = members[:]
	axioms: [dynamic]^Pred
	for name in axiom_names {
		used: ^Pred
		name, is_found, hash := strings.partition(name, "#")
		for axiom in verifier.axioms do if axiom.name == name do used = axiom
		if used == nil || is_found != "" && hash != hash_of_name(axiom_name(used), "", used.name, used.place.line) do return false
		if is_found != "" do theorem.found_axioms[used] = true
		append(&axioms, used)
	}
	if len(axioms) > 0 && !slice.contains(calls[:], verifier.about_axioms) do append(&calls, verifier.about_axioms)
	theorem.calls, theorem.relies_on, theorem.may_not_end = calls, axioms, may_not_end
	return true
}

dependencies :: proc(theorem: ^Theorem) -> (uses, together, axioms: []string) {
	names, members, axiom_names: [dynamic]string
	for member in theorem.together do append(&members, fmt.aprintf("%s#%s", cache_name(member), certificate(member)))
	for used in theorem.calls do if !used.is_about_axioms && !slice.contains(theorem.together, used) {
		name := cache_name(used)
		if theorem.found[used] do name = fmt.aprintf("%s#%s", name, certificate(used))
		add_once(&names, name)
	}
	for axiom in theorem.relies_on {
		append(&axiom_names, fmt.aprintf("%s#%s", axiom.name, hash_of_name(axiom_name(axiom), "", axiom.name, axiom.place.line)) if theorem.found_axioms[axiom] else axiom.name)
	}
	slice.sort(names[:])
	return names[:], members[:], axiom_names[:]
}

// Other processes can work on the same file at the same time, so the cache is locked, read again and changed.
save_cache :: proc(pkg: ^Package, is_finished := false) {
	cache := &verifier.cache
	cache.saved = time.tick_now()
	if cache.path == "" || options.record != "" do return // these proofs were made with other candidates
	theorems: map[string]Cached_Theorem
	for theorem in verifier.all do if !theorem.trusted && !theorem.is_discovered || is_proved(theorem) && !theorem.trusted {
		if theorem.budget_hit do continue // a later run may have a larger budget
		has_failed := !is_proved(theorem) && theorem.state != .Not_Needed && theorem.state != .Not_Tried
		if !is_proved(theorem) && (!has_failed || !is_finished || len(theorem.entry.text.buf) == 0 || is_interrupted) do continue
		cached := Cached_Theorem{
			location = absolute_place(line_of(theorem)),
			statements = statements_of(theorem),
			certificate = certificate_of_failure(theorem) if has_failed else certificate(theorem),
			may_not_end = theorem.may_not_end,
			endings = theorem.endings,
			has_floats = theorem.has_floats,
			is_wrong = theorem.is_wrong,
			how = theorem.how,
		}
		if theorem.lemma == nil {
			cached.code_hash = hash_of_body(theorem)
			cached.length = theorem.lit.end.line - line_of(theorem)
		}
		if has_failed do cached.failure = message_for_cache(theorem)
		else do cached.uses, cached.together, cached.axioms = dependencies(theorem)
		theorems[cache_name(theorem)] = cached
	}
	places: map[string][]string
	for block in pkg.blocks do if block.number != 0 {
		key := key_of_place(block)
		if strings.has_suffix(block.new_place, fmt.tprintf("#%s", block.hash)) do places[key] = block.around
		else if around, is_known := places_in_cache()[key]; is_known do places[key] = around
	}
	begin_scratch()
	context.allocator = context.temp_allocator
	lock := lock_cache()
	defer unlock_file(lock)
	old, bytes := read_cache_file(cache.path)
	if old.file == cache.file do for name, cached in old.theorems do if name not_in theorems {
		if is_still_right(name, cached) do theorems[name] = cached
		else if is_there(name) do theorems[name] = {how = cached.how}
	}
	if len(theorems) == 0 && len(places) == 0 {
		if bytes != nil do os.remove(cache.path)
		return
	}
	encoded, error := cbor.marshal(Cache_File{format = CACHE_FORMAT, file = cache.file, theorems = theorems, places = places}, cbor.ENCODE_FULLY_DETERMINISTIC)
	if error != nil {
		log_line("failed encoding the cache: %v", error)
		return
	}
	if slice.equal(encoded, bytes) do return
	// first beside it, so that nobody ever sees half of it, also if this is interrupted
	half := fmt.aprintf("%s.half", cache.path)
	write_error := os.write_entire_file(half, encoded)
	if write_error == nil do write_error = os.rename(half, cache.path)
	if write_error != nil {
		os.remove(half)
		log_line("failed writing the cache to %s: %v", cache.path, write_error)
	}
}

is_there :: proc(name: string) -> bool { for theorem in verifier.all do if !theorem.is_discovered && cache_name(theorem) == name do return true; return false }

is_still_right :: proc(name: string, cached: Cached_Theorem) -> bool {
	for theorem in verifier.all do if cache_name(theorem) == name {
		if theorem.state == .Not_Proved || theorem.state == .Postponed do return false
		if certificate(theorem) == cached.certificate do return true
	}
	for statement in cached.statements {
		path := statement.location[:max(strings.last_index_byte(statement.location, ':'), 0)]
		is_known := path in known_proof_files
		for source in verifier.sources do is_known ||= absolute_path(source.path) == path
		if !is_known && os.exists(path) do return true
	}
	return false
}

// Reading all of them takes much longer than a run where everything is in the cache, so it happens once a day.
// A file that isn't there may be on a disk that isn't either, so its cache stays for a month.
delete_caches_without_file :: proc() {
	DAY :: 24 * time.Hour
	age :: proc(info: os.File_Info) -> time.Duration { return time.since(info.modification_time) }
	begin_scratch()
	context.allocator = context.temp_allocator
	folder := cache_folder()
	if folder == "" do return
	stamp := fmt.aprintf("%s/cleaned", folder)
	if info, error := os.stat(stamp, context.allocator); error == nil && age(info) < DAY do return
	lock := lock_cache()
	defer unlock_file(lock)
	_ = os.write_entire_file(stamp, "")
	infos, error := os.read_all_directory_by_path(folder, context.allocator)
	if error != nil do return
	for info in infos do if strings.has_suffix(info.name, ".cbor") && age(info) > 30 * DAY {
		path := fmt.aprintf("%s/%s", folder, info.name)
		if cache, bytes := read_cache_file(path); bytes != nil && !os.exists(strings.truncate_to_byte(cache.file, '|')) do os.remove(path)
	}
}

cache_folder :: proc() -> string { home := os.get_env("LOCALAPPDATA" when ODIN_OS == .Windows else "HOME", context.allocator); return "" if home == "" else fmt.aprintf("%s/.cache/odin-prover", home) }

read_cache_file :: proc(path: string) -> (cache: Cache_File, bytes: []byte) {
	error: os.Error
	bytes, error = os.read_entire_file(path, context.allocator)
	if error != nil do return {}, nil
	if cbor.unmarshal(bytes, &cache) != nil || cache.format != CACHE_FORMAT do return {}, bytes
	return
}

// Waits until no other odin-prover has it.
lock_cache :: proc() -> Lock {
	os.make_directory_all(cache_folder())
	return lock_file(fmt.tprintf("%s/lock", cache_folder()))
}

statements_of :: proc(theorem: ^Theorem) -> []Statement {
	statements: [dynamic]Statement
	add :: proc(statements: ^[dynamic]Statement, clauses: []Clause, line: int, hash: string) {
		for clause in clauses do append(statements, Statement{clause.text, absolute_place(clause.line), absolute_place(line), hash})
	}
	if theorem.lemma != nil {
		append(&statements, Statement{text = theorem.lemma.text, location = absolute_place(theorem.lemma.place.line)})
		return statements[:]
	}
	tokens := verifier.cache.tokens
	add(&statements, theorem.spec.clauses[:], theorem.line, hash_of_procedure(tokens, theorem))
	for loop in find_loops(theorem.lit.body) do add(&statements, theorem.loops[loop.pos.offset].clauses[:], loop.pos.line, hash_of_line(tokens, loop.pos.line))
	for ghost in theorem.ghosts {
		after := tokens_between(tokens, ghost.offset + 1, len(verifier.file.src))
		line := after[0].line if len(after) > 0 else theorem.lit.end.line
		add(&statements, ghost.clauses[:], line, hash_of_line(tokens, line))
	}
	return statements[:]
}

add_source :: proc(cache: ^Cache, name, text: string, line: int) {
	is_only_here := strings.contains(name, "@")
	name := name_in_file(name)
	source := Source{name = name, file = source_of(line), is_only_here = is_only_here, hash = hash_of(text)}
	for i := 0; i < len(text); i += 1 {
		from := i
		for i < len(text) && is_part_of_name(text[i]) do i += 1
		if i > from do source.names[text[from:i]] = true
	}
	if name not_in cache.by_name do cache.by_name[name] = {}
	append(&cache.by_name[name], len(cache.sources))
	append(&cache.sources, source)
}

collect_sources :: proc() {
	cache := &verifier.cache
	tokens := cache.tokens
	text_of :: proc(tokens: []Code_Token, from, to: int) -> string {
		builder := strings.builder_make()
		for token in tokens_between(tokens, from, to) {
			strings.write_string(&builder, token.text)
			strings.write_byte(&builder, '\n')
		}
		return strings.to_string(builder)
	}
	base := strings.builder_make()
	fmt.sbprintf(&base, "%d %d ieee=%t\n", ODIN_COMPILE_TIMESTAMP, CACHE_FORMAT, options.ieee)
	for declaration in verifier.file.decls {
		start := declaration.pos.offset
		if d, ok := declaration.derived_stmt.(^ast.Value_Decl); ok do for attr in d.attributes do start = min(start, attr.pos.offset)
		text := text_of(tokens, start, declaration.end.offset)
		#partial switch d in declaration.derived_stmt {
		case ^ast.Import_Decl:
		case ^ast.Value_Decl: for name in d.names {
			key := plain_name(name)
			if file := source_of(d.pos.line); file != nil do if literal, resolved := file.literal_aliases[key]; resolved do text = fmt.aprintf("%s\n%s", text, literal)
			add_source(cache, key, text, d.pos.line)
		}
		case: strings.write_string(&base, text)
		}
	}
	cache.base = hash_of(strings.to_string(base))
	for &source in verifier.sources do for other in source.imports {
		add_source(cache, other.name, fmt.aprintf("import %s %s %s", other.name, other.path, "" if other.owner == nil else other.owner.prefix), source.first_line)
	}
	names := strings.builder_make()
	for named in all_named(&verifier.definitions) {
		if named.kind != .Lemma do add_source(cache, named.name, named.text, named.line)
		if named.kind == .Axiom do fmt.sbprintf(&names, "%s ", named.name)
	}
	for lemma in verifier.lemma_theorems {
		add_source(cache, lemma.key, lemma.lemma.text, line_of(lemma))
		fmt.sbprintf(&names, "%s ", lemma.key)
	}
	if verifier.about_axioms != nil do add_source(cache, AXIOMS, strings.to_string(names), line_of(verifier.about_axioms))
	for invariant in verifier.type_invariants {
		builder := strings.builder_make()
		for clause in invariant.clauses do fmt.sbprintf(&builder, "%s\n", clause.text)
		add_source(cache, invariant.name, strings.to_string(builder), invariant.clauses[0].line if len(invariant.clauses) > 0 else 0)
	}
	for theorem in verifier.procs {
		builder := strings.builder_make()
		add_clauses :: proc(builder: ^strings.Builder, what: string, number: int, clauses: []Clause) {
			for clause in clauses do fmt.sbprintf(builder, "%s %d %v: %s\n", what, number, clause.type, clause.text)
		}
		add_clauses(&builder, "procedure", 0, theorem.spec.clauses[:])
		for loop, i in find_loops(theorem.lit.body) do add_clauses(&builder, "loop", i, theorem.loops[loop.pos.offset].clauses[:])
		for ghost in theorem.ghosts {
			before := len(tokens_between(tokens, theorem.offset, ghost.offset))
			add_clauses(&builder, "after", before, ghost.clauses[:])
		}
		add_source(cache, theorem.key, strings.to_string(builder), theorem.line)
	}
}

axiom_name :: proc(axiom: ^Pred) -> string { return fmt.aprintf("axiom %s", axiom.name) }

certificate :: proc(theorem: ^Theorem) -> string {
	names := []string{"used in clauses" if theorem.in_clauses else "", ""}
	for member in circle_of(theorem) do names[1] = fmt.tprintf("%s %s", names[1], member.key)
	return hash_of_name(cache_name(theorem), strings.join(names, ""), theorem.key, line_of(theorem))
}

reached_sources :: proc(name: string, line: int) -> []bool {
	cache := &verifier.cache
	reached := make([]bool, len(cache.sources))
	waiting: [dynamic]int
	reach :: proc(cache: ^Cache, reached: []bool, waiting: ^[dynamic]int, name: string, from: ^Source_File, is_only_here := false) {
		for i in cache.by_name[name] {
			source := cache.sources[i]
			if reached[i] || (source.is_only_here || is_only_here) && source.file != from do continue
			reached[i] = true
			append(waiting, i)
		}
	}
	reach(cache, reached, &waiting, name_in_file(name), source_of(line), strings.contains(name, "@"))
	for len(waiting) > 0 {
		source := cache.sources[pop(&waiting)]
		for used in source.names do reach(cache, reached, &waiting, used, source.file)
	}
	return reached
}

hash_of_name :: proc(what, detail, name: string, line: int) -> string {
	cache := &verifier.cache
	if known, is_known := cache.hashes[what]; is_known do return known
	begin_scratch()
	context.allocator = context.temp_allocator
	reached := reached_sources(name, line)
	texts, lemmas: [dynamic]string
	for source, i in cache.sources do if reached[i] do append(&texts, fmt.aprintf("%s %s", source.name, source.hash))
	slice.sort(texts[:])
	for lemma in verifier.lemma_theorems {
		is_reached := false
		for i in cache.by_name[name_in_file(lemma.key)] do is_reached ||= reached[i]
		if is_reached do append(&lemmas, lemma.key)
	}
	inject_at(&texts, 0, cache.base, what, detail, strings.join(lemmas[:], " "))
	hash := strings.clone(hash_of(..texts[:]), cache.allocator)
	context.allocator = cache.allocator
	cache.hashes[strings.clone(what)] = hash
	return hash
}
