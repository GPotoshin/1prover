package symbolic

import "core:fmt"

// Run them with
//	odin run test/toccata/symbolic -extra-linker-flags:"-lc++"
// They are the ones of the original, with a limit of 8 iterations.

LIMIT :: 8

number :: proc(value: int) -> ^Expression { return new_clone(Expression{kind = .Literal, value = value}) }
variable :: proc(name: string) -> ^Expression { return new_clone(Expression{kind = .Variable, name = name}) }
less :: proc(a, b: ^Expression) -> ^Expression { return new_clone(Expression{kind = .Minus, left = a, right = b}) }

skip :: proc() -> ^Command { return new_clone(Command{}) }
set :: proc(name: string, e: ^Expression) -> ^Command { return new_clone(Command{kind = .Assign, name = name, value = e}) }
if_ :: proc(e: ^Expression, a, b: ^Command) -> ^Command { return new_clone(Command{kind = .If, value = e, first = a, second = b}) }
while :: proc(e: ^Expression, body: ^Command) -> ^Command { return new_clone(Command{kind = .While, value = e, first = body}) }
fail :: proc() -> ^Command { return while(number(1), skip()) } // it only gets to the limit
sequence :: proc(commands: ..^Command) -> ^Command {
	result := commands[0]
	for c in commands[1:] do result = new_clone(Command{kind = .Sequence, first = result, second = c})
	return result
}

print_symbolic :: proc(e: ^Symbolic) {
	switch e.kind {
	case .Literal:  fmt.print(e.value)
	case .Variable: fmt.printf("v%d", e.variable)
	case .Minus:
		print_symbolic(e.left)
		fmt.print(" - ")
		if e.right.kind == .Minus do fmt.print("(")
		print_symbolic(e.right)
		if e.right.kind == .Minus do fmt.print(")")
	}
}

print_constraint :: proc(c: ^Constraint) {
	switch c.kind {
	case .True:  fmt.print("true")
	case .False: fmt.print("false")
	case .Equal, .Not_Equal:
		print_symbolic(c.a)
		fmt.print(" == " if c.kind == .Equal else " != ")
		print_symbolic(c.b)
	case .And:
		print_constraint(c.left)
		fmt.print(" && ")
		print_constraint(c.right)
	case .Exists:
		fmt.printf("(exists v%d: ", c.variable)
		print_constraint(c.left)
		fmt.print(")")
	}
}

print_states :: proc(title: string, list: ^States) -> (count: int) {
	for l := list; l != nil; l = l.next do count += 1
	fmt.printf("  %s: %d\n", title, count)
	for l := list; l != nil; l = l.next {
		fmt.print("    ")
		for n := l.state.names; n != nil; n = n.next do fmt.printf("%s = v%d%s", n.name, n.variable, ", " if n.next != nil else "")
		fmt.print(" | ")
		print_constraint(l.state.constraint)
		fmt.println()
	}
	return
}

example :: proc(title: string, c: ^Command, s: State, normal, unbound, limit: int) -> bool {
	fmt.println(title)
	r := explore(LIMIT, s, c)
	counts := [3]int{print_states("normal", r.normal), print_states("unbound variable", r.unbound), print_states("loop limit", r.limit)}
	ok := counts == {normal, unbound, limit}
	if !ok do fmt.println("  UNEXPECTED")
	return ok
}

main :: proc() {
	context.allocator = context.temp_allocator
	x, y := variable("x"), variable("y")
	p1 := set("x", number(50))
	p2 := set("y", less(x, number(8)))
	p3 := sequence(p1, p2)

	final := run(nil, p3)
	fmt.print("x := 50; y := x - 8: ")
	for v := final.variables; v != nil; v = v.next do fmt.printf("%s = %d ", v.name, v.value)
	fmt.println()
	ok := final.variables.value == 42

	yes := new_clone(Constraint{kind = .True})
	empty := State{nil, yes, 0}
	with_x := State{new_clone(Name{"x", 0, nil}), yes, 1}
	not_zero := with_x
	not_zero.constraint = new_clone(Constraint{kind = .Not_Equal, a = new_clone(Symbolic{kind = .Variable}), b = new_clone(Symbolic{})})

	p7 := sequence(set("y", x), set("x", less(x, less(x, x))), if_(x, skip(), fail()))
	ok &= example("y := x - 8", p2, with_x, 1, 0, 0)
	ok &= example("x := x - 8", set("x", less(x, number(8))), with_x, 1, 0, 0)
	ok &= example("x := 50; y := x - 8", p3, empty, 1, 0, 0)
	ok &= example("y := x - 8, without x", p2, empty, 0, 1, 0)
	ok &= example("if x - 0 then x := 50 else y := x - 8", if_(less(x, number(0)), p1, p2), with_x, 2, 0, 0)
	ok &= example("y := x; x := x - 1; if y - x then skip else fail",
		sequence(set("y", x), set("x", less(x, number(1))), if_(less(y, x), skip(), fail())), with_x, 1, 0, 0)
	ok &= example("while x do x := x - 1", while(x, set("x", less(x, number(1)))), with_x, 8, 0, 1)
	ok &= example("while x do skip", while(x, skip()), with_x, 1, 0, 1)
	ok &= example("y := x; x := x - (x - x); if x then skip else fail", p7, with_x, 1, 0, 1)
	ok &= example("the same, where x isn't 0", p7, not_zero, 1, 0, 0)
	fmt.println("everything as expected" if ok else "SOMETHING IS WRONG")
}
