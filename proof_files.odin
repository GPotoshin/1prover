package main

import "core:fmt"
import "core:odin/ast"
import "core:odin/tokenizer"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strconv"
import "core:strings"

/*
The clauses of an Odin file can also be in .1prover files. These start with the package and what it imports, then come preds, lemmas,
axioms and types, and the contracts of procedures:

	@(verify = "search.odin")
	binary_search :: contract {
		requires is_sorted(arr)
		ensures ...

		loop 1 { invariant 0 <= low }
		before "return mid" { assert arr[mid] == key }
	}

The path starts at the directory of the .1prover file, or it has a collection, like core:slice/sort.odin. A loop is the first, the second ... one in
the procedure, or the one with this label. What stands between two statements says before which one it is: the statement, or a '}', whose code starts
like this, and if there are a few then also the how manieth: before "a[j] = x" 2 { ... }. If the code changes then everything is proved again, so a
clause at the wrong loop does no harm. Only what is trusted without a proof has to be looked at by somebody. So there the hash of the code is
written beside the path, and with another one nothing is believed.

A single block can also be about one place: @(Verify=search.odin:binary_search) or, with the number of a line in it, @(Verify=search.odin:binary_search:5).
There the hash of the tokens is written behind it.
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
	loop, before: string, // of a contract: which loop, or the code of a statement
	count: int, // the how manieth statement with this code, or 0
	in_contract: bool,
	place_from, place_to: int, // what comes after the path
	new_place, new_hash: string,
	theorem: ^Theorem,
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

// Nodes and obligations only have a line. In a .1prover file these are counted from (index + 1) * OUTSIDE.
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

// One name for a file, however its directory was written: './a.odin' and 'a.odin' would look like two.
path_in :: proc(directory, name: string) -> string {
	short := strings.trim_right(directory, "/")
	if short == "." || short == "" && directory == "" do return strings.clone(name)
	return fmt.aprintf("%s/%s", short, name)
}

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
		tell_at(.Unreadable, path, 0, "", "it can't be read: %v", err)
		statistics.unreadable += 1
		known_proof_files[absolute] = nil
		return nil
	}
	// Verifying 1prover itself also discovers the source of the embedded prelude.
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
	is_space :: proc(c: byte) -> bool { return c == ' ' || c == '\t' || c == '\n' || c == '\r' }
	ok = true
	complained := false
	header_at, free_from := 0, -1 // from there on nothing belongs to a block
	outside := make([]byte, len(src)) // all definitions and lemmas, where they are in the file
	for &c, i in outside do c = '\n' if src[i] == '\n' else ' '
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
		case src[i] == '@' && starts_block(rest, "verify"):
			if free_from >= 0 do copy(outside[free_from:], src[free_from:i])
			if len(found) > 0 && !found[len(found)-1].in_contract do found[len(found)-1].body = src[found[len(found)-1].place_to + 1:i]
			end, expected := split_contract(proofs, i, first_line, &found)
			if expected != "" {
				tell(.Not_Verified, line_at(src, first_line, end), "", "expected %s", expected)
				ok = false
				complained = true
			}
			i = end + 1
			free_from = i if expected == "" else -1
		case src[i] == '@' && starts_block(rest, "Verify"):
			if free_from >= 0 do copy(outside[free_from:], src[free_from:i])
			free_from = -1 // what comes next are its clauses
			line := line_at(src, first_line, i)
			start := i + strings.index_byte(rest, '=') + 1
			length := strings.index_any(src[start:], ")\n")
			if length < 0 || src[start + length] != ')' {
				tell(.Not_Verified, line, "", "this needs a ')' on the same line")
				ok = false
				complained = true
				i = start
				continue
			}
			end := start + length
			if len(found) > 0 && !found[len(found)-1].in_contract do found[len(found)-1].body = src[found[len(found)-1].place_to + 1:i]
			block := Block{proofs = proofs, line = line, place_to = end, body = src[end + 1:], body_line = line}
			text := strings.trim_space(src[start:end])
			if at := strings.last_index_byte(text, '#'); at >= 0 {
				block.hash = strings.trim_space(text[at+1:])
				text = strings.trim_space(text[:at])
			}
			colon := strings.last_index_byte(text, ':')
			if colon <= 0 || colon == len(text) - 1 {
				tell(.Not_Verified, line, "", "expected @(Verify=path:procedure) or @(Verify=path:procedure:line), got '%s'", text)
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
				block.file_name = path_of_code(proofs, path)
			}
			append(&found, block)
			i = end + 1
		case strings.has_prefix(rest, "package ") && len(found) == 0 && proofs.package_name == "" && !complained:
			i += len("package ")
			name_at := i
			for i < len(src) && !is_space(src[i]) && src[i] != ';' do i += 1
			proofs.package_name = src[name_at:i]
			header_at, free_from = i, i
		case:
			if len(found) == 0 && !is_space(src[i]) && !complained && proofs.package_name == "" {
				tell(.Not_Verified, line_at(src, first_line, i), "", "expected 'package name' or @(verify = \"file.odin\") here")
				complained = true
				ok = false
			}
			i += 1
		}
	}
	if free_from >= 0 && free_from < len(src) do copy(outside[free_from:], src[free_from:])
	proofs.header, proofs.header_line = string(outside[header_at:]), line_at(src, first_line, header_at)
	if strings.trim_space(proofs.header) == "" do proofs.header = ""
	return found[:], ok
}

line_at :: proc(src: string, first_line, at: int) -> int { return first_line + strings.count(src[:min(at, len(src))], "\n") }

path_of_code :: proc(proofs: ^Proof_File, path: string) -> string {
	path := path
	if at := strings.index_byte(path, ':'); at >= 0 do path = fmt.aprintf("%s/%s/%s", strings.trim_right(ODIN_ROOT, "/"), path[:at], path[at+1:])
	else if !os.is_absolute_path(path) do path = fmt.aprintf("%s/%s", directory_of(proofs.name), path)
	cleaned, err := filepath.clean(path, context.allocator)
	return path if err != nil else cleaned
}

// Where the comment or the string that starts here is over, or the same place if there is none
after_quote :: proc(src: string, at: int) -> int {
	rest := src[at:]
	switch {
	case strings.has_prefix(rest, "//"):
		end := strings.index_byte(rest, '\n')
		return len(src) if end < 0 else at + end
	case strings.has_prefix(rest, "/*"):
		end := strings.index(rest[2:], "*/")
		return len(src) if end < 0 else at + 2 + end + 2
	case rest != "" && (rest[0] == '"' || rest[0] == '\''):
		end := at + 1
		for end < len(src) && src[end] != rest[0] && src[end] != '\n' do end += 2 if src[end] == '\\' else 1
		return min(end + 1, len(src))
	}
	return at
}

/*
@(verify = "path", code = "hash") name :: contract { clauses loop 1 { clauses } before "code" 2 { clauses } }
Each part gets a block of its own. If something is wrong then 'end' is where, and 'expected' says what should be there.
*/
split_contract :: proc(proofs: ^Proof_File, at, first_line: int, blocks: ^[dynamic]Block) -> (end: int, expected: string) {
	Reader :: struct { src: string, at: int }
	skip :: proc(r: ^Reader) {
		for r.at < len(r.src) {
			if strings.is_space(rune(r.src[r.at])) do r.at += 1
			else if after := after_quote(r.src, r.at); after != r.at && r.src[r.at] == '/' do r.at = after
			else do return
		}
	}
	take :: proc(r: ^Reader, text: string) -> bool {
		skip(r)
		if !strings.has_prefix(r.src[r.at:], text) do return false
		r.at += len(text)
		return true
	}
	quoted :: proc(r: ^Reader) -> (text: string, ok: bool) {
		skip(r)
		if r.at >= len(r.src) || r.src[r.at] != '"' do return
		from := r.at
		r.at = after_quote(r.src, r.at)
		inside, _, is_right := strconv.unquote_string(r.src[from:r.at], context.allocator)
		return inside, is_right == nil
	}
	word :: proc(r: ^Reader) -> string {
		skip(r)
		from := r.at
		for r.at < len(r.src) && is_part_of_name(r.src[r.at]) do r.at += 1
		return r.src[from:r.at]
	}
	r := Reader{proofs.content, at + strings.index_byte(proofs.content[at:], '=') + 1}
	whole := Block{proofs = proofs, line = line_at(r.src, first_line, at), in_contract = true}
	path, has_path := quoted(&r)
	if !has_path do return r.at, "the path of an Odin file in quotes, like @(verify = \"sort.odin\")"
	whole.file_name, whole.place_from = path_of_code(proofs, path), r.at
	if take(&r, ",") {
		if word(&r) != "code" || !take(&r, "=") do return r.at, "code = \"...\""
		has_hash: bool
		if whole.hash, has_hash = quoted(&r); !has_hash do return r.at, "the hash of the code in quotes"
	}
	whole.place_to = r.at
	if !take(&r, ")") do return r.at, "')'"
	if whole.target = word(&r); whole.target == "" do return r.at, "the name of the procedure"
	for r.at < len(r.src) && r.src[r.at] == '.' { // outer.inner is inner@outer, see move_out_declarations()
		r.at += 1
		inner := word(&r)
		if inner == "" do return r.at, fmt.tprintf("the name of a procedure in '%s'", whole.target)
		whole.target = fmt.aprintf("%s@%s", inner, whole.target)
	}
	if !take(&r, "::") || word(&r) != "contract" || !take(&r, "{") do return r.at, fmt.tprintf("'%s :: contract {{'", whole.target)
	block, from := whole, r.at
	depth, is_inside := 1, false
	add :: proc(blocks: ^[dynamic]Block, block: Block, src: string, from, to, first_line: int, is_first: bool) {
		block := block
		block.body, block.body_line = src[from:to], line_at(src, first_line, from)
		if is_first || strings.trim_space(block.body) != "" do append(blocks, block)
	}
	is_first := true
	for r.at < len(r.src) {
		c := r.src[r.at]
		if after := after_quote(r.src, r.at); after != r.at {
			r.at = after
			continue
		}
		if !is_inside && depth == 1 && (c == 'l' || c == 'b') && !is_part_of_name(r.src[r.at-1]) {
			start := r.at
			kind := word(&r)
			part := whole
			part.line = line_at(r.src, first_line, start)
			is_part := false
			if kind == "loop" {
				part.loop = word(&r)
				is_part = part.loop != "" && take(&r, "{")
			} else if kind == "before" {
				part.before, is_part = quoted(&r)
				if number := word(&r); is_part && number != "" do part.count = strconv.parse_int(number, 10) or_else -1
				is_part = is_part && part.count >= 0 && take(&r, "{")
			}
			if !is_part { // it is only a name in a clause
				r.at = start + len(kind)
				continue
			}
			add(blocks, block, r.src, from, start, first_line, is_first)
			block, from, is_inside, is_first = part, r.at, true, false
			depth += 1
			continue
		}
		if c == '{' do depth += 1
		if c == '}' {
			depth -= 1
			if depth == 0 || is_inside && depth == 1 {
				add(blocks, block, r.src, from, r.at, first_line, is_first)
				if depth == 0 do return r.at, ""
				block, from, is_inside = whole, r.at + 1, false
			}
		}
		r.at += 1
	}
	return at, "a '}' for this contract"
}

starts_block :: proc(text, word: string) -> bool {
	text := text
	for part in ([]string{"@", "(", word, "="}) {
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
		tell_at(.Note, proofs.name, 0, "", "it has just been changed by something else, so the hash of the code isn't written into it this time")
		return
	}
	written := strings.to_string(builder)
	if write_err := os.write_entire_file(proofs.name, written); write_err != nil {
		tell_at(.Note, proofs.name, 0, "", "the hash of the code can't be written into it: %v", write_err)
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

// The statement or '}' in the procedure whose code starts like this. With 0 it has to be the only one.
find_statement :: proc(theorem: ^Theorem, tokens: []Code_Token, code: string, number: int) -> (offset, line, count: int) {
	t: tokenizer.Tokenizer
	tokenizer.init(&t, code, "a contract", proc(pos: tokenizer.Pos, format: string, arguments: ..any) {})
	wanted: [dynamic]string
	for token := tokenizer.scan(&t); token.kind != .EOF; token = tokenizer.scan(&t) do if token.kind != .Semicolon || token.text != "\n" do append(&wanted, token.text)
	search: for token, i in tokens do if token.offset > theorem.lit.body.pos.offset && token.offset < theorem.lit.end.offset && i + len(wanted) <= len(tokens) {
		for text, k in wanted do if tokens[i+k].text != text do continue search
		if len(wanted) == 0 || !starts_statement(theorem.lit.body, token.offset) do continue
		count += 1
		if count == max(number, 1) do offset, line = token.offset, token.line
	}
	return
}

// outer.inner for inner@outer
name_with_outer :: proc(name: string) -> string {
	parts := strings.split(name, "@")
	slice.reverse(parts)
	return strings.join(parts, ".")
}

find_loop :: proc(theorem: ^Theorem, name: string) -> ^ast.Stmt {
	loops := find_loops(theorem.lit.body)
	if number, is_number := strconv.parse_int(name, 10); is_number do return loops[number-1] if number > 0 && number <= len(loops) else nil
	for loop in loops {
		label: ^ast.Expr
		#partial switch one in loop.derived {
		case ^ast.For_Stmt: label = one.label
		case ^ast.Range_Stmt: label = one.label
		}
		if label != nil && plain_name(label) == name do return loop
	}
	return nil
}

// Where in the code is what this part of a contract is about?
locate_part :: proc(block: ^Block, theorem: ^Theorem, tokens: []Code_Token) -> (about: Location, line, offset: int) {
	loops := len(find_loops(theorem.lit.body))
	if block.loop != "" {
		about.loop = find_loop(theorem, block.loop)
		if about.loop != nil do about.theorem, line = theorem, about.loop.pos.line
		else do tell(.Not_Verified, block.line, theorem.name, "there is no loop %s in it, but %s", block.loop, "only one" if loops == 1 else fmt.tprintf("%d", loops) if loops > 0 else "none at all")
	} else {
		count: int
		offset, line, count = find_statement(theorem, tokens, block.before, block.count)
		if count == 1 && block.count == 0 || block.count > 0 && count >= block.count do about.theorem = theorem
		else if count == 0 do tell(.Not_Verified, block.line, theorem.name, "no statement in it starts with '%s'", block.before)
		else do tell(.Not_Verified, block.line, theorem.name, "%d statements in it start with '%s'. Which one? Like before %q 1", count, block.before, block.before)
	}
	if about.theorem == nil do theorem.spec.broken = true
	else do about.hash = hash_of_line(tokens, line)
	return
}

attach_block :: proc(block: ^Block, tokens: []Code_Token, procs: []^Theorem, definitions: ^Definitions) {
	spec: Spec
	parse_clauses(&spec, block.body, block.body_line)
	add_definitions(definitions, spec.definitions)
	source: ^Source_File
	target := absolute_path(block.file_name)
	for &other in verifier.sources do if other.file != nil && absolute_path(other.path) == target do source = &other
	if source == nil {
		tell(.Not_Verified, block.line, "", "%s can't be read, so nothing is known about '%s'", block.file_name, name_with_outer(block.target))
		statistics.not_verified += 1
		return
	}
	tokens, procs := tokens, slice.clone(procs)
	for len(tokens) > 0 && tokens[0].line < source.first_line do tokens = tokens[1:]
	for len(tokens) > 0 && tokens[len(tokens)-1].line > source.last_line do tokens = tokens[:len(tokens)-1]
	in_file := 0
	for theorem in procs do if source_of(theorem.line) == source {
		procs[in_file] = theorem
		in_file += 1
	}
	procs = procs[:in_file]
	is_part := block.loop != "" || block.before != ""
	is_line := block.number != 0 || is_part
	about: Location
	if block.target != "" do about = locate(block.target, 0, tokens, procs)
	line, offset := 0, 0
	if is_part && about.theorem != nil {
		about, line, offset = locate_part(block, about.theorem, tokens)
		if about.theorem == nil do return
	} else if is_line && !is_part {
		if about.theorem != nil do line = about.theorem.line + block.number - 1
		else if block.target == "" do line = source.first_line + block.number - 1
		inside := about.theorem
		about = locate("", line, tokens, procs) if line != 0 else {}
		if inside != nil && about.theorem != inside do about = {theorem = inside}
	}
	is_right := block.hash == "" || block.hash == about.hash || is_part
	if about.hash == "" || is_line && !is_right {
		switch {
		case about.theorem == nil && block.target != "":
			tell(.Not_Verified, block.line, "", "there is no procedure '%s' in %s", name_with_outer(block.target), block.file_name)
			for theorem in procs do if block.target == without_file(theorem.name) do detail("but there is one in another procedure: %s :: contract", name_with_outer(theorem.name))
		case block.hash != "": tell(.Not_Verified, block.line, block.target, "the code that this is about has moved or changed. A contract finds it by its loops and statements: 'loop 1 {{ ... }}' and 'before \"code\" {{ ... }}'. Or say which line it is now, without a hash")
		case: tell(.Not_Verified, block.line, "", "there is no code on line %d of %s", block.number, block.target if block.target != "" else block.file_name)
		}
		statistics.not_verified += 1
		return
	}
	is_trusted := false
	for clause in spec.clauses do is_trusted ||= clause.type == .Trusted
	if !is_right && is_trusted {
		tell(.Not_Verified, block.line, about.theorem.name, "its code in %s has changed since this was written, and it is trusted without a proof. If it is still right then delete the old hash", block.file_name)
		about.theorem.is_outdated = true
		return
	}
	number := line - about.theorem.line + 1 if is_line && about.theorem != nil else line_in_file(line) if is_line else 0
	block.theorem, block.new_hash = about.theorem, about.hash
	if from := source_of(block.line); about.theorem != nil && (about.theorem.written_in == nil || given_files[absolute_path(from.path)]) do about.theorem.written_in = from
	if block.in_contract do block.new_place = fmt.aprintf(", code = %q", about.hash) if is_trusted else ""
	else do block.new_place = fmt.aprintf("%s%s#%s", about.theorem.name if about.theorem != nil else "", fmt.tprintf("%s%d", ":" if about.theorem != nil else "", number) if is_line else "", about.hash)
	// What only has a new line is written at once, and what is changed when it is proved. What doesn't fit there doesn't get a hash,
	// because that would bring it back to the same wrong line when somebody corrects the number.
	keep_place :: proc(block: ^Block, about: Location, number: int) {
		if block.in_contract {
			if block.hash == "" do write_place(block)
			return
		}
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
		tell(.Not_Verified, block.line, "", "line %d isn't in a procedure, so there can only be definitions", line_in_file(line))
		statistics.not_verified += 1
		return
	}
	fits := true
	wrong :: proc(theorem: ^Theorem, line: int, what: string) -> bool {
		tell(.Not_Verified, line, "", "%s", what)
		theorem.spec.broken = true
		return false
	}
	ghost: Ghost
	for clause in spec.clauses do switch clause.type {
	case .Requires, .Ensures, .Trusted, .Where, .Modifies:
		if is_header do append(&theorem.spec.clauses, clause)
		else do fits = wrong(theorem, clause.line, "this belongs to a procedure, so it can't be about a loop or a line of it")
	case .Decreases, .Invariant:
		if loop != nil {
			about_loop := theorem.loops[loop.pos.offset]
			append(&about_loop.clauses, clause)
			theorem.loops[loop.pos.offset] = about_loop
		} else if clause.type == .Decreases && is_header do append(&theorem.spec.clauses, clause)
		else do fits = wrong(theorem, clause.line, "this belongs to a loop, as in loop 1 { ... }")
	case .Assert, .Use, .Label, .Ghost, .Witness:
		first := offset
		if first == 0 do for token in tokens do if is_line && token.line == line {
			first = token.offset
			break
		}
		if !is_line || !starts_statement(theorem.lit.body, first) {
			fits = wrong(theorem, clause.line, "this belongs between two statements, as in before \"return x\" { ... }")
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
	block.hash = block.new_hash
	proofs.has_new_places = true
}

// If the code of a block has changed, but its clauses are proved for the new one, then that is what it is about from now on.
write_proved_places :: proc(pkg: ^Package) {
	for block in pkg.blocks do if block.theorem != nil && block.theorem.is_reliable && block.new_place != "" && block.new_hash != block.hash do write_place(block)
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
