package colis

import "core:fmt"

// Run them with
//	odin run test/toccata/colis

say :: proc(parts: ..^Text) -> ^Term { // echo "..."
	return new_clone(Term{kind = .Call, words = list(one(literal("echo")), one(..parts))})
}

command :: proc(name: string, arguments: ..^Words) -> ^Term {
	return new_clone(Term{kind = .Call, words = new_clone(Words{kind = .One, text = literal(name), next = list(..arguments)})})
}

literal :: proc(text: string) -> ^Text { return new_clone(Text{kind = .Literal, text = text}) }
variable :: proc(name: string) -> ^Text { return new_clone(Text{kind = .Variable, text = name}) }
parameter :: proc(number: int) -> ^Text { return new_clone(Text{kind = .Argument, number = number}) }
output :: proc(term: ^Term) -> ^Text { return new_clone(Text{kind = .Output, term = term}) }

join_text :: proc(parts: []^Text) -> (text: ^Text) {
	#reverse for part in parts {
		part.next = text
		text = part
	}
	return
}

one :: proc(parts: ..^Text) -> ^Words { return new_clone(Words{kind = .One, text = join_text(parts)}) }
unquoted :: proc(parts: ..^Text) -> ^Words { return new_clone(Words{kind = .Split, text = join_text(parts)}) }
words_of :: proc(name: string) -> ^Words { return new_clone(Words{kind = .Variable, name = name}) }

list :: proc(parts: ..^Words) -> (words: ^Words) {
	#reverse for part in parts {
		part.next = words
		words = part
	}
	return
}

simple :: proc(kind: Term_Kind) -> ^Term { return new_clone(Term{kind = kind}) }
with :: proc(kind: Term_Kind, first: ^Term, second: ^Term = nil, third: ^Term = nil) -> ^Term {
	return new_clone(Term{kind = kind, first = first, second = second, third = third})
}
set :: proc(name: string, parts: ..^Text) -> ^Term { return new_clone(Term{kind = .Set_String, name = name, text = join_text(parts)}) }
set_list :: proc(name: string, parts: ..^Words) -> ^Term { return new_clone(Term{kind = .Set_List, name = name, words = list(..parts)}) }
for_each :: proc(name: string, words: ^Words, body: ^Term) -> ^Term {
	return new_clone(Term{kind = .For, name = name, words = words, first = body})
}

block :: proc(terms: ..^Term) -> ^Term {
	result := terms[len(terms)-1]
	#reverse for term in terms[:len(terms)-1] do result = with(.Sequence, term, result)
	return result
}

strings_of :: proc(texts: ..string) -> (result: ^Strings) {
	#reverse for text in texts do result = new_clone(Strings{text, result})
	return
}

example :: proc(name: string, program: Program, arguments: ^Strings, input, expected: string, behaviour := Behaviour.Normal, value := true) -> bool {
	r := run_program(program, arguments, input, 1000)
	ok := r.output == expected && r.behaviour == behaviour && r.value == value
	fmt.printf("%s: %v %v, %q%s\n", name, r.behaviour, r.value, r.output, "" if ok else "  UNEXPECTED")
	return ok
}

main :: proc() {
	context.allocator = context.temp_allocator
	ok := true

	// for x in one $(echo "two  three"); do echo "<$x>"; done
	ok &= example("for", Program{body = for_each("x", list(one(literal("one")), unquoted(output(say(literal("two  three"))))),
		say(literal("<"), variable("x"), literal(">")))}, nil, "", "<one>\n<two>\n<three>\n")

	// all() { do { echo "$0"; shift; } while not "$0" = "" }; all a b c
	ok &= example("shift", Program{
		new_clone(Procedure{"all", with(.Do_While,
			block(say(parameter(0)), simple(.Shift)),
			with(.If, command("equal", one(parameter(0)), one()), simple(.False), simple(.True))), nil}),
		command("all", one(literal("a")), one(literal("b")), one(literal("c"))),
	}, nil, "", "a\nb\nc\n")

	// x=1; (x=2; echo $x); echo $x
	ok &= example("process", Program{body = block(set("x", literal("1")),
		with(.Process, block(set("x", literal("2")), say(variable("x")))), say(variable("x")))}, nil, "", "2\n1\n")

	// cat | upper
	ok &= example("pipe", Program{body = with(.Pipe, command("cat"), command("upper"))}, nil, "hello", "HELLO")

	// list=(a "b c"); echo $list "$1"
	ok &= example("list", Program{body = block(set_list("list", one(literal("a")), one(literal("b c"))),
		command("echo", words_of("list"), one(parameter(1))))}, strings_of("x", "y"), "", "a b c y\n")

	// if fatal then echo yes else echo no; exit false; echo never
	ok &= example("if, exit", Program{body = block(with(.If, simple(.Fatal), say(literal("yes")), say(literal("no"))),
		with(.Exit, simple(.False)), say(literal("never")))}, nil, "", "no\n", .Exit, false)

	// x=$(echo hi; false); a failing $(...) is fatal here
	ok &= example("fatal", Program{body = block(set("x", output(block(say(literal("hi")), simple(.False)))), say(variable("x")))},
		nil, "", "", .Fatal, false)

	// forever() { forever }; forever
	ok &= example("forever", Program{new_clone(Procedure{"forever", command("forever"), nil}), command("forever")},
		nil, "", "", .Nothing, false)

	fmt.println("everything as expected" if ok else "SOMETHING IS WRONG")
}
