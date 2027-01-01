package path_resolution

/*
Finds what a path like "../lib/./libz.a" leads to in a file system with symbolic links, translated from WhyML:
https://toccata.gitlabpages.inria.fr/toccata/gallery/path_resolution.en.html

What is proved about resolve(), at the end: it always comes to an end, a directory that it finds is the one
that the path leads to, and if it finds none then the path doesn't lead anywhere, for example because its
links go in circles.
*/

Component_Kind :: enum {
	Down, // to what has the name
	Up, // ".."
	Here, // "."
}

Component :: struct {
	kind: Component_Kind,
	name: string,
	next: ^Component, // nil at the end of the path
}

Entry_Kind :: enum {
	Directory,
	Absolute_Link, // from the root
	Relative_Link, // from the directory that it is in
}

Entry :: struct {
	name: string,
	kind: Entry_Kind,
	directory: int, // for a Directory
	path: ^Component, // for a link
	next: ^Entry,
}

// These have numbers, 0 is the root.
Directory :: struct {
	parent: int, // the root is its own one
	entries: ^Entry,
}

/* @Verif
Directories :: map[int]Directory


points_into :: pred(entries: ^Entry, count: int) {
	entries == nil || (entries.kind == .Directory ==> 0 <= entries.directory && entries.directory < count) && points_into(entries.next, count)
}

is_file_system :: pred(ds: []Directory) {
	len(ds) > 0 && (forall d in 0..<len(ds) ::
		0 <= ds[d].parent && ds[d].parent < len(ds) && points_into(ds[d].entries, len(ds)))
}

start :: func(e: ^Entry, d: Zahl) -> Zahl {
	0 if e.kind == .Absolute_Link else d
}
*/

/* @Verif
first :: func(ds: Directories, d: Zahl, path: ^Component) -> ^Entry {
	find_entry(ds[d].entries, path.name)
}
*/

// The path leads from d to the directory r, and that takes so many steps. The ones for the links count too.
/* @Verif
leads_to :: pred(ds: Directories, d: Zahl, path: ^Component, r: Zahl, steps: Nat) {
	decreases steps
	path == nil && r == d && steps == 0 ||
	path != nil && path.kind == .Here && leads_to(ds, d, path.next, r, steps - 1) ||
	path != nil && path.kind == .Up && leads_to(ds, ds[d].parent, path.next, r, steps - 1) ||
	path != nil && path.kind == .Down && first(ds, d, path) != nil && (
		first(ds, d, path).kind == .Directory &&
			leads_to(ds, first(ds, d, path).directory, path.next, r, steps - 1) ||
		first(ds, d, path).kind != .Directory && (exists m: Zahl, i: Nat, j: Nat ::
			leads_to(ds, start(first(ds, d, path), d), first(ds, d, path).path, m, i) &&
			leads_to(ds, m, path.next, r, j) && steps == i + j + 1))
}

unique :: lemma(ds: Directories, d: Zahl, path: ^Component, r, r2: Zahl, steps, steps2: Nat) {
	requires leads_to(ds, d, path, r, steps) && leads_to(ds, d, path, r2, steps2)
	ensures r == r2 && steps == steps2
}
*/

// The other clauses use this procedure to say what a path means, so here is what it finds.
/* @Verif
is_one_of :: pred(entry, entries: ^Entry) { entries != nil && (entry == entries || is_one_of(entry, entries.next)) }
has_name :: pred(entries: ^Entry, name: string) { entries != nil && (entries.name == name || has_name(entries.next, name)) }

find_entry_is_right :: lemma(entries: ^Entry, name: string) {
	ensures find_entry(entries, name) != nil ==> find_entry(entries, name).name == name && is_one_of(find_entry(entries, name), entries)
	ensures find_entry(entries, name) == nil ==> !has_name(entries, name)
}
*/
find_entry :: proc(entries: ^Entry, name: string) -> ^Entry {
	if entries == nil || entries.name == name do return entries
	return find_entry(entries.next, name)
}

// The links that are being followed. A path that comes to one of these again never gets to its end.
Link :: struct {
	directory: int, // that it is in
	name: string,
	next: ^Link,
}

/* @Verif
member :: pred(links: ^Link, d: Zahl, name: string) {
	links != nil && (links.directory == d && links.name == name || member(links.next, d, name))
}

ensures result == member(links, d, name)
*/
is_member :: proc(links: ^Link, d: int, name: string) -> bool {
	return links != nil && (links.directory == d && links.name == name || is_member(links.next, d, name))
}

// It ends because there are fewer and fewer links that it isn't following yet.
/* @Verif
free_in :: func(entries: ^Entry, d: Zahl, active: ^Link) -> Nat {
	0 if entries == nil else
	free_in(entries.next, d, active) + (0 if entries.kind == .Directory || member(active, d, entries.name) else 1)
}

free :: func(ds: Directories, count: Zahl, active: ^Link) -> Nat {
	decreases count
	0 if count <= 0 else free_in(ds[count - 1].entries, count - 1, active) + free(ds, count - 1, active)
}

free_in_positive :: lemma(entries: ^Entry, d: Zahl, active: ^Link) {
	ensures free_in(entries, d, active) >= 0
}
free_positive :: lemma(ds: Directories, count: Zahl, active: ^Link) {
	ensures free(ds, count, active) >= 0
}

fewer_in :: lemma(entries: ^Entry, d: Zahl, link: ^Link) {
	requires link != nil
	ensures free_in(entries, d, link) <= free_in(entries, d, link.next)
}
fewer :: lemma(ds: Directories, count: Zahl, link: ^Link) {
	requires link != nil
	ensures free(ds, count, link) <= free(ds, count, link.next)
}

less_in :: lemma(entries: ^Entry, link: ^Link) {
	requires link != nil && find_entry(entries, link.name) != nil && find_entry(entries, link.name).kind != .Directory &&
		!member(link.next, link.directory, link.name)
	ensures free_in(entries, link.directory, link) < free_in(entries, link.directory, link.next)
}
less :: lemma(ds: Directories, count: Zahl, link: ^Link) {
	requires link != nil && 0 <= link.directory && link.directory < count &&
		find_entry(ds[link.directory].entries, link.name) != nil && find_entry(ds[link.directory].entries, link.name).kind != .Directory &&
		!member(link.next, link.directory, link.name)
	ensures free(ds, count, link) < free(ds, count, link.next)
}

found_is_valid :: lemma(entries: ^Entry, name: string, count: Zahl) {
	requires points_into(entries, count) && find_entry(entries, name) != nil && find_entry(entries, name).kind == .Directory
	ensures 0 <= find_entry(entries, name).directory && find_entry(entries, name).directory < count
}
*/

// If one of the active links leads somewhere, then the rest of the path does too, and in fewer steps.
/* @Verif
is_needed :: pred(ds: Directories, active: ^Link, d: Zahl, path: ^Component) {
	forall a: Zahl, name: string :: member(active, a, name) ==>
		find_entry(ds[a].entries, name) != nil && find_entry(ds[a].entries, name).kind != .Directory &&
		(forall m: Zahl, i: Nat :: leads_to(ds, start(find_entry(ds[a].entries, name), a), find_entry(ds[a].entries, name).path, m, i) ==>
			(exists r: Zahl, j: Nat :: leads_to(ds, d, path, r, j) && j <= i))
}

requires is_file_system(ds)
requires 0 <= d && d < len(ds)
requires is_needed(ds, active, d, path)
ensures result < len(ds)
ensures result >= 0 ==> (exists steps: Nat :: leads_to(ds, d, path, result, steps))
ensures result < 0 ==> (forall r: Zahl, steps: Nat :: !leads_to(ds, d, path, r, steps))
decreases free(ds, len(ds), active), path
*/
resolve_from :: proc(ds: []Directory, d: int, path: ^Component, active: ^Link) -> int {
	/* @Verif
	use forall ds: Directories, d: Zahl, p: ^Component, r, r2: Zahl, i, j: Nat :: unique(ds, d, p, r, r2, i, j)
	*/
	if path == nil {
		return d
	}
	switch path.kind {
	case .Here:
		// @Verif assert forall r: Zahl, i: Nat :: leads_to(ds, d, path.next, r, i) == leads_to(ds, d, path, r, i + 1)
		return resolve_from(ds, d, path.next, active)
	case .Up:
		// @Verif assert forall r: Zahl, i: Nat :: leads_to(ds, ds[d].parent, path.next, r, i) == leads_to(ds, d, path, r, i + 1)
		return resolve_from(ds, ds[d].parent, path.next, active)
	case .Down:
	}

	entry := find_entry(ds[d].entries, path.name)
	if entry == nil do return -1
	// @Verif use found_is_valid(ds[d].entries, path.name, len(ds))
	if entry.kind == .Directory {
		// @Verif assert forall r: Zahl, i: Nat :: leads_to(ds, entry.directory, path.next, r, i) == leads_to(ds, d, path, r, i + 1)
		return resolve_from(ds, entry.directory, path.next, active)
	}
	if is_member(active, d, path.name) do return -1

	from := 0 if entry.kind == .Absolute_Link else d
	link := new_clone(Link{d, path.name, active})
	middle := resolve_from(ds, from, entry.path, link)
	if middle < 0 do return -1
	/* @Verif
	assert forall r: Zahl, i, j: Nat :: leads_to(ds, from, entry.path, middle, i) && leads_to(ds, middle, path.next, r, j) ==>
		leads_to(ds, d, path, r, i + j + 1)
	*/
	return resolve_from(ds, middle, path.next, active)
}

// The directory that the path leads to from the directory d, or -1 if there is none.
/* @Verif
requires is_file_system(ds)
requires 0 <= d && d < len(ds)
ensures result >= 0 ==> (exists steps: Nat :: leads_to(ds, d, path, result, steps))
ensures result < 0 ==> (forall r: Zahl, steps: Nat :: !leads_to(ds, d, path, r, steps))
*/
resolve :: proc(ds: []Directory, d: int, path: ^Component) -> int {
	return resolve_from(ds, d, path, nil)
}


// POSIX

// POSIX says it in another way: a link is replaced by its path in front of the rest of the path, and that
// is followed then. This leads to the same directories.
/* @Verif
append :: func(path, rest: ^Component) -> ^Component {
	rest if path == nil else &Component{path.kind, path.name, append(path.next, rest)}
}

leads_to_by_posix :: pred(ds: Directories, d: Zahl, path: ^Component, r: Zahl, steps: Nat) {
	decreases steps
	path == nil && r == d && steps == 0 ||
	path != nil && path.kind == .Here && leads_to_by_posix(ds, d, path.next, r, steps - 1) ||
	path != nil && path.kind == .Up && leads_to_by_posix(ds, ds[d].parent, path.next, r, steps - 1) ||
	path != nil && path.kind == .Down && first(ds, d, path) != nil && (
		first(ds, d, path).kind == .Directory &&
			leads_to_by_posix(ds, first(ds, d, path).directory, path.next, r, steps - 1) ||
		first(ds, d, path).kind != .Directory &&
			leads_to_by_posix(ds, start(first(ds, d, path), d), append(first(ds, d, path).path, path.next), r, steps - 1))
}

one_after_another :: lemma(ds: Directories, d: Zahl, p, q: ^Component, m, r: Zahl, i, j: Nat) {
	requires leads_to(ds, d, p, m, i) && leads_to(ds, m, q, r, j)
	ensures leads_to(ds, d, append(p, q), r, i + j)
	decreases i
}

in_two_parts :: lemma(ds: Directories, d: Zahl, p, q: ^Component, r: Zahl, n: Nat) {
	requires leads_to(ds, d, append(p, q), r, n)
	ensures exists m: Zahl, i, j: Nat :: leads_to(ds, d, p, m, i) && leads_to(ds, m, q, r, j) && i + j == n
	decreases n
	assert forall m: Zahl, i: Nat :: p != nil && p.kind == .Here && leads_to(ds, d, p.next, m, i) ==> leads_to(ds, d, p, m, i + 1)
	assert forall m: Zahl, i: Nat :: p != nil && p.kind == .Up && leads_to(ds, ds[d].parent, p.next, m, i) ==> leads_to(ds, d, p, m, i + 1)
	assert forall m: Zahl, i: Nat :: p != nil && p.kind == .Down && first(ds, d, p) != nil && first(ds, d, p).kind == .Directory &&
		leads_to(ds, first(ds, d, p).directory, p.next, m, i) ==> leads_to(ds, d, p, m, i + 1)
	assert forall k, m: Zahl, i, j: Nat :: p != nil && p.kind == .Down && first(ds, d, p) != nil && first(ds, d, p).kind != .Directory &&
		leads_to(ds, start(first(ds, d, p), d), first(ds, d, p).path, k, i) && leads_to(ds, k, p.next, m, j) ==> leads_to(ds, d, p, m, i + j + 1)
}

posix_is_right :: lemma(ds: Directories, d: Zahl, p: ^Component, r: Zahl, n: Nat) {
	requires leads_to_by_posix(ds, d, p, r, n)
	ensures leads_to(ds, d, p, r, n)
	decreases n
	use forall r: Zahl, n: Nat :: in_two_parts(ds, start(first(ds, d, p), d), first(ds, d, p).path, p.next, r, n)
}

posix_is_complete :: lemma(ds: Directories, d: Zahl, p: ^Component, r: Zahl, n: Nat) {
	requires leads_to(ds, d, p, r, n)
	ensures leads_to_by_posix(ds, d, p, r, n)
	decreases n
}
*/
