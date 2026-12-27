package main

import "core:fmt"
import "core:odin/ast"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strconv"
import "core:strings"

/*
The clauses of an Odin file can also be in .odin-prover files. These start with the package and what it imports, then come preds, lemmas,
axioms and types, and then blocks that say what code they are about:

	@(Verify=search.odin:binary_search#5d0c3a5f1e0b9c27)
	requires is_sorted(arr)
	ensures ...

	@(Verify=search.odin:binary_search:5#99b1c0f4d2a86e35)
	invariant 0 <= low

The path starts at the directory of the .odin-prover file, or it has a collection, like core:slice/sort.odin. After it there is the name of a
procedure, and for what is about a line of it also which one, the first line is 1: the one with the 'for', or the statement or '}' that
asserts, uses and labels are put in front of. A line of the file is fine too, that becomes this when the hash is added.

The hash is the one of the tokens of the procedure or the line. If it isn't the same anymore then the code has moved or changed, and
find_line() looks for where it is now, by the hash and by the lines that were around it, which are in the cache. A wrong guess does no
harm, because everything is proved for the code as it is. If that works then the new place and hash are written into the file. Only
what is trusted without a proof has to be looked at by somebody.
*/
Proof_File :: struct {
	name: string,
	index: int,
	content, written, package_name: string,
	imports: [dynamic]Import,
	header: string,
	header_line: int,
	blocks: []Block,
	changes: [dynamic]Text_Change,
	has_new_places: bool,
}

Block :: struct {
	proofs: ^Proof_File,
	line: int,
	file_name, target, hash: string,
	number: int, // of the line in the procedure, or in the file if there is no target
	place_from, place_to: int, // what comes after the path
	new_place: string,
	theorem: ^Theorem,
	around: []string,
	body: string,
	body_line: int,
}

Text_Change :: struct {
	from, to: int,
	text: string,
}

proof_files: [dynamic]^Proof_File

known_proof_files: map[string]^Proof_File

built_ins: ^Proof_File

// Nodes and obligations only have a line. In a .odin-prover file these are counted from (index + 1) * OUTSIDE.
OUTSIDE :: 1 << 32

place :: proc(line: int) -> string {
	if line < OUTSIDE {
		source := source_of(line)
		return fmt.tprintf("%s:%d", verifier.path if source == nil else source.path, line_in_file(line))
	}
	return place_in_proofs(line)
}

place_in_proofs :: proc(line: int) -> string { return fmt.tprintf("%s:%d", proof_files[line / OUTSIDE - 1].name, line % OUTSIDE) }

absolute_place :: proc(line: int) -> string {
	source := source_of(line)
	return fmt.aprintf("%s:%d", absolute_path(verifier.path if source == nil else source.path), line_in_file(line))
}

line_in_file :: proc(line: int) -> int { source := source_of(line); return line if source == nil else line - source.first_line + 1 }

directory_of :: proc(path: string) -> string { directory := filepath.dir(path); return "." if directory == "" else directory }

// The same few paths are needed thousands of times, and each time the system would look at every directory in it.
absolute_paths: map[string]string

absolute_path :: proc(path: string) -> string {
	if known, is_known := absolute_paths[path]; is_known do return known
	context.allocator = permanent_allocator
	kept := strings.clone(path)
	absolute, err := os.get_absolute_path(kept, context.allocator)
	absolute_paths[kept] = kept if err != nil else absolute
	return absolute_paths[kept]
}

read_proof_file :: proc(path: string) -> ^Proof_File {
	absolute := absolute_path(path)
	if known, is_known := known_proof_files[absolute]; is_known do return known
	content, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		log("failed reading %s: %v\n", path, err)
		statistics.unreadable += 1
		known_proof_files[absolute] = nil
		return nil
	}
	// Verifying odin-prover itself also discovers the source of the embedded prelude.
	// Only reuse an identical copy. Other packages can use the same file name.
	if built_ins != nil && filepath.base(path) == built_ins.name && string(content) == built_ins.content {
		known_proof_files[absolute] = built_ins
	} else {
		known_proof_files[absolute] = add_proof_file(path, string(content))
	}
	return known_proof_files[absolute]
}

add_proof_file :: proc(name, content: string) -> ^Proof_File {
	proofs := new(Proof_File)
	proofs^ = {name = name, index = len(proof_files), content = content, written = content}
	append(&proof_files, proofs)
	ok: bool
	find_imports(proofs.content, 1, &proofs.imports)
	for &other in proofs.imports do if other.name == "" do other.name = name_of_import(other.path)
	proofs.blocks, ok = split_blocks(proofs)
	if !ok do statistics.not_verified += 1
	return proofs
}

split_blocks :: proc(proofs: ^Proof_File) -> (blocks: []Block, ok: bool) {
	src := proofs.content
	found: [dynamic]Block
	first_line := (proofs.index + 1) * OUTSIDE + 1
	line_at :: proc(src: string, first_line, at: int) -> int { return first_line + strings.count(src[:at], "\n") }
	is_space :: proc(c: byte) -> bool { return c == ' ' || c == '\t' || c == '\n' || c == '\r' }
	ok = true
	complained := false
	header_at := 0
	for i := 0; i < len(src); {
		rest := src[i:]
		switch {
		case strings.has_prefix(rest, "//"):
			end := strings.index_byte(rest, '\n')
			i = len(src) if end < 0 else i + end
		case strings.has_prefix(rest, "/*"):
			end := strings.index(rest[2:], "*/")
			i = len(src) if end < 0 else i + 2 + end + 2
		case src[i] == '"':
			i += 1
			for i < len(src) && src[i] != '"' && src[i] != '\n' do i += 2 if src[i] == '\\' else 1
			i += 1
		case src[i] == '@' && starts_block(rest):
			line := line_at(src, first_line, i)
			start := i + strings.index_byte(rest, '=') + 1
			length := strings.index_any(src[start:], ")\n")
			if length < 0 || src[start + length] != ')' {
				log("%s: this needs a ')' on the same line\n", place_in_proofs(line))
				ok = false
				complained = true
				i = start
				continue
			}
			end := start + length
			if len(found) == 0 && proofs.header != "" do proofs.header = proofs.header[:i - header_at]
			if len(found) > 0 do found[len(found)-1].body = src[found[len(found)-1].place_to + 1:i]
			block := Block{proofs = proofs, line = line, place_to = end, body = src[end + 1:], body_line = line}
			text := strings.trim_space(src[start:end])
			if at := strings.last_index_byte(text, '#'); at >= 0 {
				block.hash = strings.trim_space(text[at+1:])
				text = strings.trim_space(text[:at])
			}
			colon := strings.last_index_byte(text, ':')
			if colon <= 0 || colon == len(text) - 1 {
				log("%s: expected @(Verify=path:procedure) or @(Verify=path:procedure:line), got '%s'\n", place_in_proofs(line), text)
				ok = false
			} else {
				path := strings.trim_space(text[:colon])
				block.target = strings.trim_space(text[colon+1:])
				if number, is_line := strconv.parse_int(block.target, 10); is_line {
					block.number, block.target = number, ""
					if before := strings.last_index_byte(path, ':'); before >= 0 && !strings.contains_any(path[before:], "/.") {
						block.target, path = strings.trim_space(path[before+1:]), strings.trim_space(path[:before])
					}
				}
				block.place_from = start + strings.index(src[start:end], path) + len(path) + 1
				if at := strings.index_byte(path, ':'); at >= 0 do path = fmt.aprintf("%s/%s/%s", strings.trim_right(ODIN_ROOT, "/"), path[:at], path[at+1:])
				else if !os.is_absolute_path(path) do path = fmt.aprintf("%s/%s", directory_of(proofs.name), path)
				cleaned, err := filepath.clean(path, context.allocator)
				block.file_name = path if err != nil else cleaned
			}
			append(&found, block)
			i = end + 1
		case strings.has_prefix(rest, "package ") && len(found) == 0 && proofs.package_name == "" && !complained:
			i += len("package ")
			name_at := i
			for i < len(src) && !is_space(src[i]) && src[i] != ';' do i += 1
			proofs.package_name = src[name_at:i]
			header_at = i
			proofs.header, proofs.header_line = src[i:], line_at(src, first_line, i)
		case:
			if len(found) == 0 && !is_space(src[i]) && !complained && proofs.package_name == "" {
				log("%s: expected 'package name' or @(Verify=path:procedure) here\n", place_in_proofs(line_at(src, first_line, i)))
				complained = true
				ok = false
			}
			i += 1
		}
	}
	return found[:], ok
}

starts_block :: proc(text: string) -> bool {
	text := text
	for part in ([]string{"@", "(", "Verify", "="}) {
		text = strings.trim_left(text, " \t")
		if !strings.has_prefix(text, part) do return false
		text = text[len(part):]
	}
	return true
}

write_places :: proc(proofs: ^Proof_File) {
	slice.sort_by(proofs.changes[:], proc(a, b: Text_Change) -> bool { return a.from < b.from })
	builder := strings.builder_make()
	from := 0
	for change in proofs.changes {
		strings.write_string(&builder, proofs.content[from:change.from])
		strings.write_string(&builder, change.text)
		from = change.to
	}
	strings.write_string(&builder, proofs.content[from:])
	now, err := os.read_entire_file(proofs.name, context.temp_allocator)
	if err != nil || string(now) != proofs.written {
		log("%s has just been changed by something else, so where its clauses belong isn't written into it this time\n", proofs.name)
		return
	}
	written := strings.to_string(builder)
	if write_err := os.write_entire_file(proofs.name, written); write_err != nil {
		log("failed writing to %s: %v\n", proofs.name, write_err)
		return
	}
	proofs.written = written
}

Location :: struct {
	theorem: ^Theorem,
	is_header: bool,
	loop: ^ast.Stmt,
	hash: string,
}

locate :: proc(name: string, line: int, tokens: []Code_Token, procs: []^Theorem) -> (found: Location) {
	for theorem in procs {
		if line == 0 ? theorem.name != name : (line < theorem.line || line > theorem.lit.end.line) do continue
		found = {theorem = theorem, is_header = line == 0 || line == theorem.line}
		for loop in find_loops(theorem.lit.body) do if loop.pos.line == line do found.loop = loop
	}
	if found.is_header do found.hash = hash_of_procedure(tokens, found.theorem)
	else if line != 0 do found.hash = hash_of_line(tokens, line)
	return
}

LINES_AROUND :: 3

Code_Line :: struct {
	line: int,
	hash: string,
}

lines_of_code :: proc(tokens: []Code_Token) -> []Code_Line {
	lines: [dynamic]Code_Line
	for from := 0; from < len(tokens); {
		to := from
		for to < len(tokens) && tokens[to].line == tokens[from].line do to += 1
		if tokens[from].text != ";" do append(&lines, Code_Line{tokens[from].line, hash_of_line(tokens[from:to], tokens[from].line)})
		from = to
	}
	return lines[:]
}

// First the ones above, beginning with the nearest, then the ones below
lines_around :: proc(lines: []Code_Line, at: int) -> []string {
	around := make([]string, 2 * LINES_AROUND)
	for i in 0..<LINES_AROUND {
		if at - 1 - i >= 0 do around[i] = lines[at-1-i].hash
		if at + 1 + i < len(lines) do around[LINES_AROUND+i] = lines[at+1+i].hash
	}
	return around
}

/*
The line with this hash, and if there are a few then the one with the most of the old lines around it. If there is none then the line
itself was changed, and it is the one between those that were around it.
*/
find_line :: proc(lines: []Code_Line, hash: string, around: []string, preferred: ^Theorem) -> (line: int) {
	for needs_hash in ([2]bool{true, false}) {
		best, second := -1, -1
		for one, at in lines {
			if needs_hash && one.hash != hash do continue
			points := 0
			if len(around) > 0 do for other, i in lines_around(lines, at) do if other != "" && other == around[i] do points += 2 * (LINES_AROUND - i % LINES_AROUND)
			if !needs_hash && points < 2 * LINES_AROUND do continue // at least one of the lines beside it
			if preferred != nil && one.line >= preferred.line && one.line <= preferred.lit.end.line do points += 1
			if points > best do best, second, line = points, best, one.line
			else if points > second do second = points
		}
		if best > second do return
	}
	return 0
}

// The name in the cache of the lines around the code of a block
key_of_place :: proc(block: ^Block) -> string {
	return fmt.aprintf("%s %s:%d#%s", absolute_path(block.proofs.name), block.target, block.number, block.hash)
}

attach_block :: proc(block: ^Block, tokens: []Code_Token, procs: []^Theorem, definitions: ^Definitions) {
	here := place(block.line)
	spec: Spec
	parse_clauses(&spec, block.body, block.body_line)
	add_definitions(definitions, spec.definitions)
	source: ^Source_File
	target := absolute_path(block.file_name)
	for &other in verifier.sources do if other.file != nil && absolute_path(other.path) == target do source = &other
	tokens, procs := tokens, slice.clone(procs)
	for len(tokens) > 0 && tokens[0].line < source.first_line do tokens = tokens[1:]
	for len(tokens) > 0 && tokens[len(tokens)-1].line > source.last_line do tokens = tokens[:len(tokens)-1]
	in_file := 0
	for theorem in procs do if source_of(theorem.line) == source {
		procs[in_file] = theorem
		in_file += 1
	}
	procs = procs[:in_file]
	is_line := block.number != 0
	about: Location
	if block.target != "" do about = locate(block.target, 0, tokens, procs)
	line := 0
	if is_line {
		if about.theorem != nil do line = about.theorem.line + block.number - 1
		else if block.target == "" do line = source.first_line + block.number - 1
		inside := about.theorem
		about = locate("", line, tokens, procs) if line != 0 else {}
		if inside != nil && about.theorem != inside do about = {theorem = inside}
	}
	is_right := about.hash != "" && (block.hash == "" || block.hash == about.hash)
	lines := lines_of_code(tokens) if is_line else nil
	if !is_right && is_line && block.hash != "" {
		if found := find_line(lines, block.hash, places_in_cache()[key_of_place(block)], about.theorem); found != 0 {
			line = found
			about = locate("", line, tokens, procs)
			log("%s: this is about line %d of %s now%s\n", here, line_in_file(line), block.file_name, "" if about.hash == block.hash else ", by the code around it")
			is_right = true
		}
	}
	if about.hash == "" || is_line && !is_right {
		switch {
		case !is_line: log("%s: there is no procedure '%s' in %s\n", here, block.target, block.file_name)
		case block.hash != "": log("%s: the code that this is about isn't in %s anymore, or is there more than once. Say which line it is now, without a hash\n", here, block.file_name)
		case: log("%s: there is no code on line %d of %s\n", here, block.number, block.target if block.target != "" else block.file_name)
		}
		statistics.not_verified += 1
		return
	}
	if !is_right {
		for clause in spec.clauses do if clause.type == .Trusted {
			log("%s: '%s' of %s has changed since this was written, and it is trusted without a proof. If it is still right then delete the old hash\n", here, block.target, block.file_name)
			about.theorem.is_outdated = true
			return
		}
	}
	number := line - about.theorem.line + 1 if is_line && about.theorem != nil else line_in_file(line) if is_line else 0
	block.theorem, block.new_place = about.theorem, fmt.aprintf("%s%s#%s", about.theorem.name if about.theorem != nil else "", fmt.tprintf("%s%d", ":" if about.theorem != nil else "", number) if is_line else "", about.hash)
	if is_line {
		for one, at in lines do if one.line == line do block.around = lines_around(lines, at)
	}
	// What only has a new line is written at once, and what is changed when it is proved. What doesn't fit there doesn't get a hash,
	// because that would bring it back to the same wrong line when somebody corrects the number.
	keep_place :: proc(block: ^Block, about: Location, number: int) {
		if block.hash == "" || block.hash == about.hash do write_place(block)
		if block.hash == about.hash do block.target, block.number = about.theorem.name if about.theorem != nil else "", number
	}
	theorem, is_header, loop := about.theorem, about.is_header, about.loop
	if spec.broken {
		if theorem != nil do theorem.spec.broken = true
		else do statistics.not_verified += 1
		return
	}
	if len(spec.clauses) == 0 {
		keep_place(block, about, number)
		return
	}
	if theorem == nil {
		log("%s: line %d isn't in a procedure, so there can only be definitions\n", here, line_in_file(line))
		statistics.not_verified += 1
		return
	}
	fits := true
	wrong :: proc(theorem: ^Theorem, line: int, what: string) -> bool {
		log("%s: %s\n", place(line), what)
		theorem.spec.broken = true
		return false
	}
	ghost: Ghost
	for clause in spec.clauses do switch clause.type {
	case .Requires, .Ensures, .Trusted, .Where:
		if is_header do append(&theorem.spec.clauses, clause)
		else do fits = wrong(theorem, clause.line, fmt.tprintf("this belongs to a procedure, so its block has to be about one: @(Verify=...:%s)", theorem.name))
	case .Decreases, .Invariant:
		if loop != nil {
			about_loop := theorem.loops[loop.pos.offset]
			append(&about_loop.clauses, clause)
			theorem.loops[loop.pos.offset] = about_loop
		} else if clause.type == .Decreases && is_header do append(&theorem.spec.clauses, clause)
		else do fits = wrong(theorem, clause.line, "this belongs to a loop, so its block has to be about the line with the 'for'")
	case .Assert, .Use, .Label, .Ghost:
		first := 0
		for token in tokens do if is_line && token.line == line {
			first = token.offset
			break
		}
		if !is_line || !starts_statement(theorem.lit.body, first) {
			fits = wrong(theorem, clause.line, "this belongs between two statements, so its block has to be about a line that starts with a statement or a '}'")
			continue
		}
		ghost.offset = first - 1
		append(&ghost.clauses, clause)
	}
	if len(ghost.clauses) > 0 do append(&theorem.ghosts, ghost)
	if fits do keep_place(block, about, number)
}

write_place :: proc(block: ^Block) {
	proofs := block.proofs
	if block.new_place == "" || strings.trim_space(proofs.content[block.place_from:block.place_to]) == block.new_place do return
	change := Text_Change{block.place_from, block.place_to, block.new_place}
	is_known := false
	for &other in proofs.changes do if other.from == change.from do other, is_known = change, true // it's in two packages, or changed again
	if !is_known do append(&proofs.changes, change)
	block.hash = block.new_place[strings.last_index_byte(block.new_place, '#')+1:]
	proofs.has_new_places = true
}

// If the code of a block has changed, but its clauses are proved for the new one, then that is what it is about from now on.
write_proved_places :: proc(pkg: ^Package) {
	for block in pkg.blocks do if block.theorem != nil && block.theorem.is_reliable && block.new_place != "" && !strings.has_suffix(block.new_place, fmt.tprintf("#%s", block.hash)) do write_place(block)
	write_new_places()
}

write_new_places :: proc() {
	for proofs in proof_files do if proofs.has_new_places {
		write_places(proofs)
		proofs.has_new_places = false
	}
}

starts_statement :: proc(body: ^ast.Stmt, offset: int) -> bool {
	Search :: struct {
		offset: int,
		found: bool,
	}
	search := Search{offset = offset}
	walk(body, &search, proc(search: ^Search, node: ^ast.Node) -> bool {
		#partial switch n in node.derived {
		case ^ast.Block_Stmt:
			for statement in n.stmts do search.found ||= statement.pos.offset == search.offset
			search.found ||= n.close.offset == search.offset
		case ^ast.Case_Clause: for statement in n.body do search.found ||= statement.pos.offset == search.offset
		case ^ast.Proc_Lit: return false
		}
		return true
	})
	return search.found
}
