package main

import "base:runtime"
import "core:fmt"
import "core:mem/virtual"
import "core:odin/ast"
import "core:odin/parser"
import "core:odin/tokenizer"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "core:text/scanner"
import "core:time"

/*
Packages are the ones of Odin. An Odin file that needs one only for its clauses can have the import in there:

	// @Verif import "../order"

Packages with a collection, like core:slice, are only looked at if there are .1prover files about them, here in collections/core/slice.
Only what these name is in the text.

The files of a directory can also be programs of their own, for 'odin run file.odin -file'. If more than one of them declares the
same name then each file has its own one, and all the rest is still for all of them.

What is read here is one text with all the files of a package, after the ones that it imports. So there is one syntax tree, and every
line and offset is there only once, see place(). Every package is only proved in its own text, in the others its theorems have a
real one.
*/
Package :: struct {
	arena: virtual.Arena,
	path, directory, name, prefix, key: string,
	odin_files: [dynamic]^Odin_File,
	left_out: [dynamic]string, // files of other packages in the same folder
	proof_files: [dynamic]^Proof_File,
	blocks: [dynamic]^Block,
	imports: [dynamic]^Package,
	verifier: Verifier,
	unfinished: int,
	is_loading, is_broken, is_collection: bool,
	wanted: map[string]bool,
	is_finished: bool,
}

Source_File :: struct {
	path: string,
	owner: ^Package,
	first_line, last_line: int,
	file: ^Odin_File,
	proofs: ^Proof_File,
	imports: []Import,
	names: map[string]string,
	library: string, // like core:unicode/utf8, if it isn't in the text and only some of its names are
	is_asked: bool,
	title, results: ^Log_Entry,
}

Odin_File :: struct {
	path: string,
	tree: ^ast.File,
	content, why_not: string,
	errors: [dynamic]Syntax_Error, // of Odin
	imports: [dynamic]Import,
	has_clauses: bool,
}

Import :: struct {
	name, path: string,
	line: int,
	owner: ^Package,
}

Directory :: struct {
	path: string,
	odin_files: [dynamic]^Odin_File,
	proof_files: [dynamic]^Proof_File,
}

// Prefer the checkout being verified. A binary built in another checkout
// must not load a second copy of the contracts from the build directory.
collections_root := #directory + "collections/"

locate_collections :: proc(inputs: []string) -> bool {
	found := ""
	for input in inputs {
		path := absolute_path(input)
		if !os.is_directory(path) do path = directory_of(path)
		for {
			if os.exists(fmt.tprintf("%s/built_in.1prover", path)) && os.is_directory(fmt.tprintf("%s/collections", path)) {
				root := fmt.aprintf("%s/collections/", path)
				if found != "" && found != root do return false
				found = root
				break
			}
			parent := directory_of(path)
			if parent == path do break
			path = parent
		}
	}
	if found != "" do collections_root = found
	return true
}

path_in_collection :: proc(path: string) -> string {
	inside := strings.trim_prefix(path, ODIN_ROOT)
	if inside == path do return path
	collection, _, rest := strings.partition(strings.trim_left(inside, "/"), "/")
	return fmt.tprintf("%s:%s", collection, rest)
}

packages: [dynamic]^Package // the imported ones are before those that import them

known_directories: map[string]^Directory

known_packages: map[string]^Package

asked_files: map[string]bool

read_directory :: proc(path: string) -> ^Directory {
	absolute := absolute_path(path)
	if known, is_known := known_directories[absolute]; is_known do return known
	context.allocator = permanent_allocator
	directory := new(Directory)
	directory.path = path
	known_directories[absolute] = directory
	infos, error := os.read_all_directory_by_path(path, context.allocator)
	if error != nil do return directory
	slice.sort_by(infos, proc(a, b: os.File_Info) -> bool { return a.name < b.name })
	for info in infos {
		if strings.has_prefix(info.name, ".") || info.type == .Directory do continue
		name := path_in(path, info.name)
		if strings.has_suffix(info.name, ".1prover") do if proofs := read_proof_file(name); proofs != nil do append(&directory.proof_files, proofs)
		if !strings.has_suffix(info.name, ".odin") do continue
		file := read_odin_file(name)
		if file.tree != nil && !is_for_this_system(file.tree, info.name) && !named_files[absolute_path(name)] do continue
		append(&directory.odin_files, file)
	}
	return directory
}

read_odin_file :: proc(path: string) -> ^Odin_File {
	file := new_clone(Odin_File{path = path})
	content, error := os.read_entire_file(path, context.allocator)
	if error != nil {
		file.why_not = fmt.aprintf("it can't be read: %v", error)
		return file
	}
	tree, errors := parse_odin(path, string(content))
	file.errors, file.content = errors, string(content)
	if tree == nil {
		file.why_not = strings.clone("Odin can't parse it")
		return file
	}
	file.tree = tree
	for declaration in tree.decls {
		#partial switch d in declaration.derived_stmt {
		case ^ast.Import_Decl:
			append(&file.imports, Import{name = d.name.text, path = strings.trim(d.relpath.text, "\"`"), line = d.pos.line})
		case ^ast.Expr_Stmt: // the parser of Odin leaves that to the compiler
			call, is_call := d.expr.derived_expr.(^ast.Call_Expr)
			if is_call do if _, is_directive := call.expr.derived_expr.(^ast.Basic_Directive); is_directive do continue
			file.tree, file.why_not = nil, fmt.aprintf("line %d is neither a declaration nor in a procedure", d.pos.line)
			return file
		}
	}
	for comments in tree.comments do if has_verif(comments) {
		file.has_clauses = true
		for comment in comments.list do if strings.contains(comment.text, "@Verif") do find_imports(comment.text, comment.pos.line, &file.imports)
	}
	for &other in file.imports do if other.name == "" do other.name = name_of_import(other.path)
	return file
}

Syntax_Error :: struct {
	line, column: int,
	text: string,
}

syntax_errors: [dynamic]Syntax_Error

parse_odin :: proc(path, content: string) -> (file: ^ast.File, errors: [dynamic]Syntax_Error) {
	NO_POSITION :: tokenizer.Pos{}
	tree := ast.new(ast.File, NO_POSITION, NO_POSITION)
	tree.src = content
	tree.fullpath = path
	odin_parser := parser.default_parser()
	syntax_errors = {}
	odin_parser.err = proc(pos: tokenizer.Pos, format: string, arguments: ..any) { append(&syntax_errors, Syntax_Error{pos.line, pos.column, fmt.aprintf(format, ..arguments)}) }
	is_parsed := parser.parse_file(&odin_parser, tree) && tree.syntax_error_count == 0
	if is_parsed do write_short_forms(tree)
	return tree if is_parsed else nil, syntax_errors
}

name_of_import :: proc(path: string) -> string { return path[strings.last_index_any(path, "/:")+1:] }

// import "path" | import name "path", in clauses
find_imports :: proc(text: string, first_line: int, imports: ^[dynamic]Import) {
	s: scanner.Scanner
	start := 2 if strings.has_prefix(text, "//") || strings.has_prefix(text, "/*") else 0
	text := text[start:]
	scanner.init(&s, text, "")
	s.error = proc(s: ^scanner.Scanner, message: string) {}
	s.flags -= {.Scan_Floats}
	for token := scanner.scan(&s); token != scanner.EOF; {
		if token != scanner.Ident || scanner.token_text(&s) != "import" {
			token = scanner.scan(&s)
			continue
		}
		found := Import{line = first_line + strings.count(text[:s.tok_pos], "\n")}
		token = scanner.scan(&s)
		if token == scanner.Ident {
			found.name = strings.clone(scanner.token_text(&s))
			token = scanner.scan(&s)
		}
		if token != scanner.String do continue
		found.path = strings.clone(strings.trim(scanner.token_text(&s), "\""))
		append(imports, found)
		token = scanner.scan(&s)
	}
}

// Files for something else aren't a part of the package, like with '#+build windows' or name_windows.odin.
is_for_this_system :: proc(tree: ^ast.File, name: string) -> bool {
	if !parser.match_build_tags(parser.parse_file_tags(tree^), {os = ODIN_OS, arch = ODIN_ARCH}) do return false
	stem := name[:len(name) - len(".odin")]
	for _ in 0..<2 {
		at := strings.last_index_byte(stem, '_')
		if at <= 0 do break
		end := stem[at+1:]
		system, _ := parser.get_build_os_from_string(end)
		arch := parser.get_build_arch_from_string(end)
		if system == .Unknown && arch == .Unknown do break
		if system != .Unknown && system != ODIN_OS || arch != .Unknown && arch != ODIN_ARCH do return false
		stem = stem[:at]
	}
	return true
}

usual_package :: proc(directory: ^Directory) -> (name: string) {
	files: map[string]int
	defer delete(files)
	for file in directory.odin_files do if file.tree != nil do files[file.tree.pkg_name] += 1
	for file in directory.odin_files do if file.tree != nil && files[file.tree.pkg_name] > files[name] do name = file.tree.pkg_name
	if len(directory.odin_files) > 0 do return
	for proofs in directory.proof_files do if proofs.package_name != "" do files[proofs.package_name] += 1
	for proofs in directory.proof_files do if files[proofs.package_name] > files[name] do name = proofs.package_name
	return
}

visibility :: proc(tree: ^ast.File, declaration: ^ast.Value_Decl) -> parser.Private_Flag {
	for attribute in declaration.attributes do for elem in attribute.elems {
		if plain_name(elem) == "private" do return .Package
		if pair, is_pair := elem.derived_expr.(^ast.Field_Value); is_pair && plain_name(pair.field) == "private" {
			value, is_literal := pair.value.derived_expr.(^ast.Basic_Lit)
			return .File if is_literal && strings.contains(value.tok.text, "file") else .Package
		}
	}
	return parser.parse_file_tags(tree^, context.temp_allocator).private if len(tree.tags) > 0 else .Public
}

// Odin wants one package for each directory, but some have a program in every file. The one that most files belong to is what is imported.
load_package :: proc(directory: ^Directory, is_imported := false, name := "") -> ^Package {
	path, absolute := directory.path, absolute_path(directory.path)
	usual := usual_package(directory)
	name := name if name != "" else usual
	key := absolute if name == usual else fmt.aprintf("%s|%s", absolute, name)
	if known, is_known := known_packages[key]; is_known do return known

	pkg := new_clone(Package{path = path, directory = absolute, is_loading = true}, permanent_allocator)
	defer pkg.is_loading = false
	if virtual.arena_init_growing(&pkg.arena) != nil do panic("out of memory")
	context.allocator = allocator_of(pkg)
	pkg.key = key
	known_packages[key] = pkg

	for file in directory.odin_files {
		if file.tree == nil && name == usual || file.tree != nil && file.tree.pkg_name == name do append(&pkg.odin_files, file)
		else do append(&pkg.left_out, file.path)
	}
	pkg.is_collection = strings.has_prefix(absolute, collections_root)
	if pkg.is_collection do for proofs in directory.proof_files do for block in proofs.blocks {
		is_there := false
		for file in pkg.odin_files do is_there ||= file.path == block.file_name
		if !is_there do append(&pkg.odin_files, read_odin_file(block.file_name))
	}
	for proofs in proof_files {
		is_member := belongs_here(proofs, directory) && (proofs.package_name == name || proofs.package_name == "" && name == usual) || pkg.is_collection && slice.contains(directory.proof_files[:], proofs)
		for &block in proofs.blocks do for file in pkg.odin_files {
			if block.file_name == "" || absolute_path(block.file_name) != absolute_path(file.path) do continue
			append(&pkg.blocks, &block)
			is_member = true
		}
		if is_member do append(&pkg.proof_files, proofs)
	}

	if pkg.is_collection do find_wanted(pkg)

	has_clauses := len(pkg.proof_files) > 0
	for file in pkg.odin_files {
		has_clauses ||= file.has_clauses
		if !asked_files[absolute_path(file.path)] do continue
		statistics.files += 1
		if file.tree == nil do continue
		has_some := file.has_clauses
		for block in pkg.blocks do has_some ||= absolute_path(block.file_name) == absolute_path(file.path)
		if has_some do statistics.lines += strings.count(file.tree.src, "\n")
		else do statistics.without_clauses += 1
	}
	for proofs in pkg.proof_files do if asked_files[absolute_path(proofs.name)] {
		statistics.files += 1
		statistics.lines += strings.count(proofs.content, "\n")
	}

	begin_entry()
	#reverse for file, i in pkg.odin_files do if file.tree == nil {
		statistics.unreadable += 1
		if len(file.errors) == 0 do tell_at(.Unreadable, file.path, 0, "", "%s", file.why_not)
		else {
			first := file.errors[0]
			tell_at(.Unreadable, file.path, first.line, "", "column %d: %s", first.column, first.text)
			for other in file.errors[1:min(len(file.errors), MOST_ERRORS)] do detail("line %d, column %d: %s", other.line, other.column, other.text)
			lines := strings.split_lines(file.content)
			if 0 < first.line && first.line <= len(lines) do for word in ([]string{"pred", "func", "lemma", "axiom"}) do if strings.contains(lines[first.line-1], fmt.tprintf(":: %s", word)) {
				detail("for Odin a %s has to be in a comment: /* @Verif ... */. Or it goes into a .1prover file", word)
			}
		}
		ordered_remove(&pkg.odin_files, i)
	}
	// without clauses it is only read if there were some before, because then save_cache() has to delete what is left of them
	if !has_clauses && !is_imported && !has_cache(key) do return nil
	if len(pkg.odin_files) + len(pkg.proof_files) == 0 do return nil // what is in the cache is still right if a mistake is taken back

	pkg.name = "main"
	if len(pkg.odin_files) > 0 do pkg.name = pkg.odin_files[0].tree.pkg_name
	else do for proofs in pkg.proof_files do if proofs.package_name != "" do pkg.name = proofs.package_name
	is_taken := false
	for _, other in known_packages do is_taken ||= other != pkg && other.name == pkg.name && other.prefix != ""
	pkg.prefix = fmt.aprintf("%s~%s.", pkg.name, hash_of(absolute)[:4]) if is_taken else fmt.aprintf("%s.", pkg.name)

	sources: [dynamic]Source_File
	for file in pkg.odin_files do append(&sources, Source_File{path = file.path, file = file, imports = slice.clone(file.imports[:]), owner = pkg})
	for proofs in pkg.proof_files do append(&sources, Source_File{path = proofs.name, proofs = proofs, imports = slice.clone(proofs.imports[:]), owner = pkg})
	for &source in sources {
		source.is_asked = asked_files[absolute_path(source.path)]
		if pkg.is_collection do for proofs in pkg.proof_files do source.is_asked ||= asked_files[absolute_path(proofs.name)]
		for &other in source.imports do if !load_import(pkg, source.path, &other) do pkg.is_broken = true
	}
	if !pkg.is_broken {
		verifier = &pkg.verifier
		verifier.sources = join_sources(pkg, sources[:])
		pkg.is_broken = !collect_theorems(pkg)
	}
	if pkg.is_broken {
		statistics.broken += 1
		if statistics.print_names do log_line("%s  %s", path, paint("not verified, some definitions are broken", .Red))
		return pkg
	}
	append(&packages, pkg)
	add_entries(pkg)
	verifier.cache.saved = time.tick_now()
	return pkg
}

// A .1prover file without blocks belongs to its directory, and one with some to the code that they are about.
belongs_here :: proc(proofs: ^Proof_File, directory: ^Directory) -> bool {
	if proofs == built_ins do return false
	here := absolute_path(directory.path)
	if absolute_path(directory_of(proofs.name)) != here do return false
	for block in proofs.blocks do if block.file_name != "" && absolute_path(directory_of(block.file_name)) == here do return true
	return len(proofs.blocks) == 0
}

load_import :: proc(pkg: ^Package, file: string, wanted: ^Import) -> bool {
	here := fmt.tprintf("%s:%d", file, wanted.line)
	path: string
	colon := strings.index_byte(wanted.path, ':')
	if colon >= 0 do path = fmt.aprintf("%s%s/%s", collections_root, wanted.path[:colon], wanted.path[colon+1:])
	else {
		error: runtime.Allocator_Error
		path, error = filepath.clean(fmt.tprintf("%s/%s", directory_of(file), wanted.path), context.allocator)
		if error != nil do path = wanted.path
	}
	directory := read_directory(path)
	if len(directory.odin_files) == 0 && len(directory.proof_files) == 0 {
		if colon >= 0 do return true // a library without clauses, or the directory of others in it
		log_line("%s: there is no package in %s", here, path)
		return false
	}
	other := load_package(directory, true)
	if other != nil && other.is_loading {
		log_line("%s: %s imports itself%s", here, wanted.path, "" if other == pkg else " by way of others")
		return false
	}
	if other == nil || other.is_broken {
		log_line("%s: the package in %s is broken", here, path)
		return false
	}
	wanted.owner = other
	for further in other.imports do add_once(&pkg.imports, further)
	add_once(&pkg.imports, other)
	return true
}

join_sources :: proc(pkg: ^Package, own: []Source_File) -> []Source_File {
	sources: [dynamic]Source_File
	for other in pkg.imports do for source in other.verifier.sources do if source.owner == other {
		source := source
		source.is_asked, source.title, source.results, source.names = false, nil, nil, nil
		append(&sources, source)
	}
	append(&sources, ..own)

	text := strings.builder_make()
	fmt.sbprintf(&text, "package %s\n", pkg.name)
	lines := 1
	for &source in sources {
		if source.proofs != nil {
			source.first_line = (source.proofs.index + 1) * OUTSIDE + 1
			source.last_line = source.first_line + OUTSIDE - 2
			continue
		}
		tree := source.file.tree
		source.first_line = lines + 1
		start := len(text.buf)
		strings.write_string(&text, tree.src)
		strings.write_string(&text, "\n\n\n") // or the comments at its end would belong to the next one
		lines += strings.count(string(text.buf[start:]), "\n")
		source.last_line = lines
		blank :: proc(text: []byte) { for &letter in text do if letter != '\n' do letter = ' ' }
		for tag in tree.tags do blank(text.buf[start:][tag.pos.offset:][:len(tag.text)])
		blank(text.buf[start:][tree.pkg_token.pos.offset:tree.pkg_decl.end.offset])
		if source.owner.is_collection && !options.try {
			from := 0
			for declaration in tree.decls do if is_wanted(source.owner, declaration) {
				// The parser starts a declaration at its name. Its attributes
				// (notably @builtin on runtime.assert) precede that position.
				first := declaration.pos.offset
				if d, ok := declaration.derived_stmt.(^ast.Value_Decl); ok do for attr in d.attributes do first = min(first, attr.pos.offset)
				blank(text.buf[start:][from:first])
				from = declaration.end.offset
			}
			blank(text.buf[start:][from:len(tree.src)])
		}
	}
	verifier.file, _ = parse_odin(pkg.path, strings.to_string(text))
	if verifier.file == nil do fmt.panicf("the files of %s can't be parsed together", pkg.path)
	return sources[:]
}

// What the blocks of a collection are about, and everything that it uses if it isn't trusted
find_wanted :: proc(pkg: ^Package) {
	Declaration :: struct {
		value: ^ast.Expr,
		is_trusted, is_wanted, is_assertion: bool,
	}
	// A block names a file, but its parameters, constants and helpers can be
	// declared anywhere in the same Odin package. Index siblings before taking
	// the transitive closure. Only join files that actually contribute to it.
	files := slice.clone_to_dynamic(pkg.odin_files[:])
	seen: map[string]bool
	for file in pkg.odin_files do seen[absolute_path(file.path)] = true
	for file in pkg.odin_files do if file.tree != nil {
		for other in read_directory(directory_of(file.path)).odin_files {
			if other.tree == nil || other.tree.pkg_name != file.tree.pkg_name || seen[absolute_path(other.path)] do continue
			seen[absolute_path(other.path)] = true
			append(&files, other)
		}
	}
	declared: map[string]Declaration
	for file, index in files do if file.tree != nil do for declaration in file.tree.decls {
		value_decl := declaration.derived_stmt.(^ast.Value_Decl) or_continue
		if index >= len(pkg.odin_files) && visibility(file.tree, value_decl) == .File do continue
		for value, i in value_decl.values {
			name := plain_name(value_decl.names[i])
			declared[name] = {value = value, is_assertion = (name == "assert" || name == "ensure") && is_marked_builtin(value_decl)}
		}
	}
	for block in pkg.blocks do if block.target in declared {
		wanted := &declared[block.target]
		wanted.is_wanted = true
		wanted.is_trusted ||= strings.contains(block.body, "trusted")
	}
	for found := true; found; {
		found = false
		for name, declaration in declared do if declaration.is_wanted && !pkg.wanted[name] {
			pkg.wanted[name] = true
			lit, is_proc := declaration.value.derived_expr.(^ast.Proc_Lit)
			seen: ^ast.Node = declaration.value
			if is_proc && (declaration.is_trusted || declaration.is_assertion) do seen = lit.type
			fields: map[^ast.Ident]bool // builtin.min isn't the min of this package
			for selector in find_all(seen, ^ast.Selector_Expr) do fields[selector.field] = true
			for ident in find_all(seen, ^ast.Ident) do if used, known := &declared[ident.name]; known && !used.is_wanted && !fields[ident] do used.is_wanted, found = true, true
		}
	}
	// name :: proc{...} with one of them in it
	for name, declaration in declared do if group, is_group := declaration.value.derived_expr.(^ast.Proc_Group); is_group {
		for member in group.args {
			condition, has_condition := member.derived_expr.(^ast.Binary_Expr)
			pkg.wanted[name] ||= pkg.wanted[plain_name(condition.left if has_condition else member)]
		}
	}
	for file in files[len(pkg.odin_files):] do for declaration in file.tree.decls {
		if !is_wanted(pkg, declaration) do continue
		append(&pkg.odin_files, file)
		break
	}
}

is_wanted :: proc(pkg: ^Package, declaration: ^ast.Stmt) -> bool {
	if value_decl, is_value_decl := declaration.derived_stmt.(^ast.Value_Decl); is_value_decl do for name in value_decl.names do if pkg.wanted[plain_name(name)] do return true
	return false
}

source_of :: proc(line: int) -> ^Source_File {
	for &source in verifier.sources do if line >= source.first_line && line <= source.last_line do return &source
	return nil
}

add_entries :: proc(pkg: ^Package) {
	for &source in verifier.sources {
		has_theorems := false
		for theorem in verifier.all do has_theorems ||= source_of(line_of(theorem)) == &source
		if !has_theorems do continue
		source.title = add_log_entry()
		for theorem in verifier.all do if source_of(line_of(theorem)) == &source && !theorem.is_discovered do theorem.entry = add_log_entry()
		source.results = add_log_entry()
		source.results.is_list = true
	}
}

// WHAT HAS TO BE PROVED: everything in the files that were asked for, and what that relies on.

// With '1prover a.1prover' it's only about the contracts in there, and not about all others for the same code.
is_asked_for :: proc(theorem: ^Theorem) -> bool {
	if !is_chosen(theorem.name) do return false
	source := source_of(line_of(theorem))
	if !source.is_asked || given_files[absolute_path(source.path)] do return true // the first is here because something relies on it
	return theorem.written_in != nil && given_files[absolute_path(theorem.written_in.path)]
}

need_asked_ones :: proc(jobs: ^[dynamic]Theorem_Job) {
	for pkg in packages do for theorem in pkg.verifier.all {
		verifier = &pkg.verifier
		if !theorem.is_discovered && source_of(line_of(theorem)).is_asked && is_asked_for(theorem) do need(jobs, theorem)
	}
	finish_packages(jobs)
	report_missing_names()
}

// A name that isn't there is a failure of the run, not a note: otherwise a typo looks like success.
report_missing_names :: proc() {
	if options.only == "" do return
	names, others: [dynamic]string
	for pkg in packages do for theorem in pkg.verifier.all do if source_of_theorem(pkg, theorem).is_asked do append(&names, theorem.name)
	for path in asked_files do for _, directory in known_directories do for file in directory.odin_files do if file.tree != nil && absolute_path(file.path) == path {
		for declaration in file.tree.decls do if value, is_value := declaration.derived_stmt.(^ast.Value_Decl); is_value do for name in value.names do append(&others, plain_name(name))
	}
	missing: [dynamic]string
	chosen := options.only
	begin_entry()
	for part in strings.split_iterator(&chosen, ",") do if name := strings.trim_space(part); !slice.contains(names[:], name) {
		if slice.contains(others[:], name) do tell_at(.Not_Verified, options.file_name, 0, name, "-only: '%s' is there, but it has no clauses", name)
		else do tell_at(.Not_Verified, options.file_name, 0, name, "-only: there is no procedure or lemma '%s'%s", name, did_you_mean(name, names[:]))
		append(&missing, name)
		statistics.broken += 1
	}
	report.missing = missing[:]
}

source_of_theorem :: proc(pkg: ^Package, theorem: ^Theorem) -> ^Source_File {
	verifier = &pkg.verifier
	return source_of(line_of(theorem))
}

need :: proc(jobs: ^[dynamic]Theorem_Job, theorem: ^Theorem) {
	theorem := real(theorem)
	if theorem.state != .Not_Needed do return
	theorem.state = .Not_Tried
	before := verifier
	defer verifier = before
	verifier = &theorem.owner.verifier
	context.allocator = allocator_of(theorem.owner)
	verifier.theorem = theorem
	log_to(theorem.entry)

	if !may_use_procedures(theorem) do return
	theorem.calls_at_start = slice.clone(theorem.calls[:])
	if !options.try && find_in_cache(theorem) { // a run is no proof, and a proof is no run
		if is_proved(theorem) do need_calls(jobs, theorem)
	} else {
		is_easy := theorem.lemma != nil && !theorem.is_about_axioms && !theorem.is_about_definitions && len(hints_of(theorem)) == 0 && (theorem.is_discovered || verifier.lemma_theorems[len(verifier.lemma_theorems)-1] != theorem)
		is_easy ||= theorem.has_partner
		if needs_others(theorem) do theorem.state = .Postponed
		else do add_job(jobs, theorem, {kind = .First_Try if is_easy else .Whole})
	}
}

add_job :: proc(jobs: ^[dynamic]Theorem_Job, theorem: ^Theorem, job: Theorem_Job) {
	job := job
	job.owner, job.theorem, job.entry = theorem.owner, theorem, theorem.entry
	append(jobs, job)
	job.owner.unfinished += 1
}

need_calls :: proc(jobs: ^[dynamic]Theorem_Job, theorem: ^Theorem) { for used in theorem.calls do need(jobs, used) }

real :: proc(theorem: ^Theorem) -> ^Theorem { return theorem if theorem.real == nil else theorem.real }

finish_job :: proc(jobs: ^[dynamic]Theorem_Job, job: Theorem_Job) {
	pkg := job.owner
	pkg.unfinished -= 1
	if is_interrupted do return
	if len(job.result.guesses) > 0 {
		context.allocator = allocator_of(pkg)
		guesses := make([]string, len(job.result.guesses))
		for &text, i in guesses do text = strings.clone(job.result.guesses[i])
		job.theorem.guesses = guesses
	}
	if is_proved(job.theorem) do need_calls(jobs, job.theorem)
	if pkg.unfinished == 0 do finish_packages(jobs)
	else if time.tick_since(pkg.verifier.cache.saved) > time.Second {
		verifier = &pkg.verifier
		save_cache(pkg)
	}
}

// A package is finished when it and the ones that it imports have no jobs, and the ones that import it are finished.
finish_packages :: proc(jobs: ^[dynamic]Theorem_Job) {
	is_settled :: proc(jobs: ^[dynamic]Theorem_Job, pkg: ^Package) -> bool {
		for other in pkg.imports do if !is_settled(jobs, other) do return false
		return pkg.unfinished == 0 && !try_again(jobs, pkg)
	}
	for changed := true; changed; {
		changed = false
		#reverse for pkg in packages {
			if pkg.is_finished do continue
			is_needed := false
			for other in packages do is_needed ||= !other.is_finished && slice.contains(other.imports[:], pkg)
			if is_needed || !is_settled(jobs, pkg) do continue
			finish_package(pkg)
			pkg.is_finished = true
			changed = true
		}
	}
}

// If a proof has found a lemma by itself, and that one isn't proved, then it could still work without it.
try_again :: proc(jobs: ^[dynamic]Theorem_Job, pkg: ^Package) -> bool {
	verifier = &pkg.verifier
	for lemma in verifier.lemma_theorems do switch real(lemma).state {
	case .Not_Needed, .Proved, .In_Cache: lemma.has_failed = false
	case .Postponed: lemma.has_failed = real(lemma).is_wrong
	case .Not_Tried, .Not_Proved: lemma.has_failed = true
	}
	for theorem in verifier.all do if is_proved(theorem) {
		needs_other := false
		for lemma in theorem.found do needs_other ||= lemma.has_failed || theorem.lemma != nil && relies_on(lemma, theorem)
		if !needs_other do continue
		forget_proof(theorem)
		theorem.state, theorem.is_second_try = .Not_Tried, false
		add_job(jobs, theorem, {kind = .First_Try if theorem.is_discovered else .Whole})
	}
	if pkg.unfinished == 0 do find_lemmas_from_below(jobs, pkg)
	return pkg.unfinished > 0
}

forget_proof :: proc(theorem: ^Theorem) {
	forget_messages(theorem.entry)
	forget_what_it_used(theorem)
}

forget_what_it_used :: proc(theorem: ^Theorem) {
	theorem.together, theorem.way = nil, nil
	clear(&theorem.found)
	clear(&theorem.for_all)
	clear(&theorem.found_axioms)
	clear(&theorem.relies_on)
	clear(&theorem.calls)
	append(&theorem.calls, ..theorem.calls_at_start)
}

// value() and values() use each other, and so do a lemma about value() and one about values(): neither can be proved before the other one, but both can
// be at once. Each may assume what all of them say for something smaller, and none is proved before all are.
prove_together :: proc(jobs: ^[dynamic]Theorem_Job, pkg: ^Package) -> (has_proved: bool) {
	start :: proc(jobs: ^[dynamic]Theorem_Job, group: []^Theorem) {
		for lemma in group {
			way := lemma.way
			forget_proof(lemma)
			lemma.together, lemma.way, lemma.is_right_together, lemma.was_together = group, way, false, true
			add_job(jobs, lemma, {kind = .Together})
		}
	}
	is_left :: proc(lemma: ^Theorem) -> bool { // or proved with one that isn't
		return (can_try_again(lemma) || is_proved(lemma) && !lemma.is_reliable) && !lemma.is_discovered && !lemma.was_together
	}
	context.allocator = allocator_of(pkg)
	lemmas := pkg.verifier.lemma_theorems
	for lemma in lemmas do if len(lemma.together) > 0 && !is_proved(lemma) {
		right: [dynamic]^Theorem
		group := lemma.together
		for member in group do if member.is_right_together do append(&right, member)
		is_done := len(right) == len(group) || lemma.needs[lemma] // or what they name isn't proved, and find_reliable() knows that
		for member in group {
			if member.is_right_together && is_done {
				member.state, has_proved = .Proved, true
				need_calls(jobs, member)
			} else if member.needs[member] do member.state = .Not_Proved
			else do member.state = .Postponed
			if !member.is_right_together do forget_what_it_used(member)
		}
		if is_done do continue
		if len(right) > 1 do start(jobs, right[:])
		else do for member in right do forget_what_it_used(member)
	}
	// In the cache there can be one without the others.
	for lemma in lemmas do if lemma.state == .In_Cache do for member in lemma.together do if can_try_again(member) {
		forget_proof(lemma)
		lemma.state, lemma.was_together, member.was_together = .Postponed, false, false
		break
	}
	for lemma in lemmas do if is_left(lemma) && !is_proved(lemma) {
		group: [dynamic]^Theorem
		append(&group, lemma)
		for i := 0; i < len(group); i += 1 do for other in lemmas do if is_left(other) && belong_together(group[i], other) do add_once(&group, other)
		preds: [dynamic]^Pred
		for member in group do append(&preds, ..member.circles)
		for member in group do if member.way = way_with(member.lemma, preds[:]); member.way == nil do if ways := ways_to_get_smaller(member); len(ways) > 0 do member.way = ways[0]
		for i := len(group) - 1; i >= 0; i -= 1 do if group[i].way == nil do ordered_remove(&group, i)
		if len(group) > 1 do start(jobs, group[:])
	}
	return
}

// It names them, or it was so before.
needs_others :: proc(lemma: ^Theorem) -> bool {
	return lemma.lemma != nil && (lemma.needs[lemma] || lemma.has_partner && lemma.how.was_together && !lemma.was_together)
}

belong_together :: proc(a, b: ^Theorem) -> bool {
	if a.needs[b] && b.needs[a] do return true
	for pred in a.circles do if slice.contains(b.circles, pred) do return true
	return false
}

// The ones that use each other, like value() and values(), and that go into something that the lemma doesn't know. For value(PLUS, {x, y}) there is
// nothing to prove about values().
preds_in_circles :: proc(lemma: ^Pred) -> []^Pred {
	found, seen: [dynamic]^Pred
	append(&seen, lemma)
	for i := 0; i < len(seen); i += 1 do for node in nodes_in(seen[i].body) do for pred in node.meanings {
		if !pred.recursive && pred.body != nil do add_once(&seen, pred)
		if len(pred.group) < 2 do continue
		at := what_it_goes_into(pred)
		if at < 0 || at >= len(node.children) || node.children[at].type != .Ident || !slice.contains(seen[i].params[:], node.children[at].text) do continue
		for member in pred.group do add_once(&found, member)
	}
	return found[:]
}

can_try_again :: proc(lemma: ^Theorem) -> bool {
	return lemma.real == nil && (lemma.state == .Postponed || lemma.state == .Not_Proved) && !lemma.is_wrong && !lemma.is_failure_in_cache
}

// If each lemma could use every other one from the start then two wrong ones could prove each other. So what isn't proved gets another try,
// with the lemmas from below that are proved by now without it.
find_lemmas_from_below :: proc(jobs: ^[dynamic]Theorem_Job, pkg: ^Package) {
	find_reliable(pkg)
	verifier = &pkg.verifier
	known := 0
	#reverse for lemma in verifier.lemma_theorems {
		defer known += int(real(lemma).is_reliable)
		if !can_try_again(lemma) || known <= lemma.known_below || needs_others(lemma) || len(lemma.together) > 0 do continue
		if lemma.is_discovered {
			if lemma.was_explored do continue
			lemma.was_explored = true
		}
		lemma.known_below, lemma.is_second_try = known, true
		add_job(jobs, lemma, {kind = .Second_Try})
	}
	if pkg.unfinished == 0 && prove_together(jobs, pkg) { // which can help the others
		find_lemmas_from_below(jobs, pkg)
		return
	}
	GUESSES_AT_ONCE :: 6
	if pkg.unfinished == 0 do for theorem in verifier.all do if !is_proved(theorem) {
		context.allocator = allocator_of(pkg)
		for added := 0; (added < GUESSES_AT_ONCE || theorem.lemma == nil) && len(theorem.guesses) > 0; theorem.guesses = theorem.guesses[1:] {
			lemma := add_found_lemma(pkg, theorem.guesses[0], line_of(theorem))
			if lemma == nil || lemma.state != .Not_Needed do continue
			added += 1
			lemma.state = .Not_Tried
			add_job(jobs, lemma, {kind = .First_Try})
		}
	}
	if pkg.unfinished == 0 do for theorem in verifier.all do if theorem.lemma == nil && theorem.state == .Postponed {
		theorem.state = .Not_Tried
		add_job(jobs, theorem, {})
	}
	if pkg.unfinished == 0 do for lemma in verifier.lemma_theorems {
		if !can_try_again(lemma) || lemma.was_explored || lemma.is_discovered || len(lemma.needs) > 0 do continue
		lemma.was_explored = true
		add_job(jobs, lemma, {kind = .Exploring})
	}
	if pkg.unfinished == 0 do for lemma in verifier.lemma_theorems do if lemma.state == .Postponed {
		lemma.state, lemma.is_second_try = .Not_Proved, true
		forget_messages(lemma.entry) // what was said about the one with others
		add_job(jobs, lemma, {})
	}
}

allocator_of :: proc(pkg: ^Package) -> runtime.Allocator { return virtual.arena_allocator(&pkg.arena) }
