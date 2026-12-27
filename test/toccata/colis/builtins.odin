package colis

import "core:strings"

// The commands that aren't procedures of the program. run() is right with any others as well, as long as they
// always do the same with the same state.
builtin :: proc(name: string, s: State) -> Result {
	first := get_argument(s.arguments, 0)
	second := get_argument(s.arguments, 1)
	switch name {
	case "echo":
		builder := strings.builder_make()
		for word := s.arguments; word != nil; word = word.next {
			strings.write_string(&builder, word.text)
			if word.next != nil do strings.write_byte(&builder, ' ')
		}
		strings.write_byte(&builder, '\n')
		return Result{.Normal, true, strings.to_string(builder), s}
	case "cat": // reads all of the input
		left := s
		left.input = ""
		return Result{.Normal, true, s.input, left}
	case "equal":
		return Result{.Normal, first == second, "", s}
	case "upper":
		left := s
		left.input = ""
		return Result{.Normal, true, strings.to_upper(s.input), left}
	}
	return Result{.Fatal, false, strings.concatenate({name, ": not found\n"}), s}
}
