package advent

// A computer with two registers and six commands

Command_Kind :: enum { Half, Triple, Increment, Jump, Jump_If_Even, Jump_If_One }

Command :: struct {
	kind: Command_Kind,
	is_b: bool, // the register
	offset: int,
}

Computer :: struct {
	a, b, next: int,
}

/* @Verif
executed :: func(i: Command, c: Computer) -> Computer {
	switch i.kind {
	case .Half: Computer{c.a, c.b / 2, c.next + 1} if i.is_b else Computer{c.a / 2, c.b, c.next + 1}
	case .Triple: Computer{c.a, c.b * 3, c.next + 1} if i.is_b else Computer{c.a * 3, c.b, c.next + 1}
	case .Increment: Computer{c.a, c.b + 1, c.next + 1} if i.is_b else Computer{c.a + 1, c.b, c.next + 1}
	case .Jump: Computer{c.a, c.b, c.next + i.offset}
	case .Jump_If_Even: Computer{c.a, c.b, c.next + (i.offset if (c.b if i.is_b else c.a) % 2 == 0 else 1)}
	case .Jump_If_One: Computer{c.a, c.b, c.next + (i.offset if (c.b if i.is_b else c.a) == 1 else 1)}
	}
}

// after n steps, and a program that has come to its end stays there
after_steps :: func(program: []Command, length: int, start: Computer, n: int) -> Computer {
	start if n <= 0 else after_one(program, length, after_steps(program, length, start, n - 1))
}
after_one :: func(program: []Command, length: int, c: Computer) -> Computer { executed(program[c.next], c) if 0 <= c.next && c.next < length else c }
*/

// @Verif ensures result == executed(i, c)
execute :: proc(i: Command, c: Computer) -> Computer {
	c := c
	register := c.b if i.is_b else c.a
	offset := 1
	switch i.kind {
	case .Half: register /= 2
	case .Triple: register *= 3
	case .Increment: register += 1
	case .Jump: offset = i.offset
	case .Jump_If_Even: if register % 2 == 0 do offset = i.offset
	case .Jump_If_One: if register == 1 do offset = i.offset
	}
	if i.is_b do c.b = register
	else do c.a = register
	c.next += offset
	return c
}

// @Verif ensures result == after_steps(program, len(program), start, steps)
run :: proc(program: []Command, start: Computer, steps: int) -> Computer {
	c := start
	for _ in 0..<steps {
		if c.next < 0 || c.next >= len(program) do continue
		c = execute(program[c.next], c)
	}
	return c
}
