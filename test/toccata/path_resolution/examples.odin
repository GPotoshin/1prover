package path_resolution

import "core:fmt"
import "core:strings"

// Run them with
//	odin run test/toccata/path_resolution

// "a/../b" as a list
read_path :: proc(text: string) -> (path: ^Component) {
	parts := strings.split(text, "/")
	#reverse for part in parts {
		switch part {
		case "":   // a//b is the same as a/b
		case ".":  path = new_clone(Component{kind = .Here, next = path})
		case "..": path = new_clone(Component{kind = .Up, next = path})
		case:      path = new_clone(Component{kind = .Down, name = part, next = path})
		}
	}
	return
}

make_directory :: proc(ds: ^[dynamic]Directory, parent: int, name: string) -> int {
	d := len(ds)
	append(ds, Directory{parent = parent})
	ds[parent].entries = new_clone(Entry{name = name, kind = .Directory, directory = d, next = ds[parent].entries})
	return d
}

make_link :: proc(ds: []Directory, parent: int, name, path: string) {
	kind: Entry_Kind = .Absolute_Link if strings.has_prefix(path, "/") else .Relative_Link
	ds[parent].entries = new_clone(Entry{name = name, kind = kind, path = read_path(path), next = ds[parent].entries})
}

main :: proc() {
	context.allocator = context.temp_allocator
	ds: [dynamic]Directory
	append(&ds, Directory{})
	usr := make_directory(&ds, 0, "usr")
	lib := make_directory(&ds, usr, "lib")
	bin := make_directory(&ds, usr, "bin")
	home := make_directory(&ds, 0, "home")
	me := make_directory(&ds, home, "me")
	make_link(ds[:], 0, "bin", "usr/bin")
	make_link(ds[:], me, "lib", "/usr/lib")
	make_link(ds[:], me, "twice", "lib/../../home/me/lib") // goes over the same link two times, but not in circles
	make_link(ds[:], me, "self", "self")
	make_link(ds[:], me, "ping", "pong/x")
	make_link(ds[:], me, "pong", "/home/me/ping")
	make_link(ds[:], usr, "here", ".")

	Example :: struct {
		from: int,
		path: string,
		expected: int,
	}
	examples := []Example{
		{0, "", 0},
		{0, "usr/lib", lib},
		{0, "../../usr/./bin", bin},
		{0, "bin", bin},
		{0, "bin/..", usr}, // of the directory behind the link
		{me, "lib", lib},
		{me, "twice/../bin", bin},
		{me, "self", -1},
		{me, "ping", -1},
		{me, "../me/pong/..", -1},
		{0, "usr/here/here/here/lib", lib},
		{0, "usr/nothing", -1},
		{home, "me/lib/../../home", home},
	}
	ok := true
	for example in examples {
		result := resolve(ds[:], example.from, read_path(example.path))
		ok &&= result == example.expected
		fmt.printf("from %d, %q leads to %d%s\n", example.from, example.path, result, "" if result == example.expected else "  UNEXPECTED")
	}
	fmt.println("everything as expected" if ok else "SOMETHING IS WRONG")
}
