package double_wp

// A compiler from a small language with assignments, if and while to a machine with a stack, that is right: if a program ends then the machine
// ends with the same variables.

Expression :: struct { // nil is 0
	kind: enum { Number, Variable, Add, Sub, Mul },
	n: int, // the number, or which variable
	left, right: ^Expression,
}

Condition :: struct { // nil is false
	kind: enum { True, Not, And, Equal, At_Most },
	a, b: ^Condition,
	x, y: ^Expression,
}

Command :: struct { // nil does nothing
	kind: enum { Assign, Then, If, While },
	variable: int,
	value: ^Expression,
	test: ^Condition,
	a, b: ^Command,
}

Operation :: enum { Push, Load, Store, Add, Sub, Mul, Jump, Jump_If_Equal, Jump_If_Not_Equal, Jump_If_At_Most, Jump_If_Greater, Halt }

Instruction :: struct {
	operation: Operation,
	n: int, // a number, a variable, or how many instructions to jump over
}

Code :: struct {
	first: Instruction,
	next: ^Code,
}

/* @Verif
// What the language means

value_of :: pred(e: ^Expression, memory: map[int]int) -> int {
	0 if e == nil else switch e.kind {
	case .Number:   e.n
	case .Variable: memory[e.n]
	case .Add:      int(Zahl(value_of(e.left, memory)) + value_of(e.right, memory))
	case .Sub:      int(Zahl(value_of(e.left, memory)) - value_of(e.right, memory))
	case .Mul:      int(Zahl(value_of(e.left, memory)) * value_of(e.right, memory))
	}
}

// What the machine does

Stack :: struct {
	top: int,
	below: ^Stack,
}
State :: struct {
	at: Zahl, // the next instruction
	stack: ^Stack,
	memory: map[int]int,
}

has_two :: pred(s: State) -> bool { s.stack != nil && s.stack.below != nil }
with_two :: pred(s: State, result: Zahl) -> State { s{at = s.at + 1, stack = &Stack{int(result), s.stack.below.below}} if has_two(s) else s }
jump_if :: pred(s: State, yes: bool, n: int) -> State { s{at = s.at + 1 + (n if yes else 0), stack = s.stack.below.below} if has_two(s) else s }

after :: pred(i: Instruction, s: State) -> State {
	switch i.operation {
	case .Push:  s{at = s.at + 1, stack = &Stack{i.n, s.stack}}
	case .Load:  s{at = s.at + 1, stack = &Stack{s.memory[i.n], s.stack}}
	case .Store: s{at = s.at + 1, stack = s.stack.below, memory = s.memory[i.n := s.stack.top]} if s.stack != nil else s
	case .Add:   with_two(s, Zahl(s.stack.below.top) + s.stack.top)
	case .Sub:   with_two(s, Zahl(s.stack.below.top) - s.stack.top)
	case .Mul:   with_two(s, Zahl(s.stack.below.top) * s.stack.top)
	case .Jump:  s{at = s.at + 1 + i.n}
	case .Jump_If_Equal:     jump_if(s, s.stack.below.top == s.stack.top, i.n)
	case .Jump_If_Not_Equal: jump_if(s, s.stack.below.top != s.stack.top, i.n)
	case .Jump_If_At_Most:   jump_if(s, s.stack.below.top <= s.stack.top, i.n)
	case .Jump_If_Greater:   jump_if(s, s.stack.below.top > s.stack.top, i.n)
	case .Halt:  s
	}
}

// The machine gets from one state to the other one.
reaches :: pred(whole: map[int]Instruction, from, to: State) -> bool { from == to || reaches(whole, after(whole[from.at], from), to) }

joined :: lemma(whole: map[int]Instruction, a, b, c: State) {
	requires reaches(whole, a, b) && reaches(whole, b, c)
	ensures reaches(whole, a, c)
}

length :: pred(code: ^Code) -> Nat { 0 if code == nil else 1 + length(code.next) }
is_at :: pred(whole: map[int]Instruction, at: Zahl, code: ^Code) -> bool { code == nil || whole[at] == code.first && is_at(whole, at + 1, code.next) }
*/

/* @Verif
ensures length(result) == length(first) + length(second)
ensures forall whole: map[int]Instruction, at: Zahl :: is_at(whole, at, result) == (is_at(whole, at, first) && is_at(whole, at + length(first), second))
*/
join :: proc(first, second: ^Code) -> ^Code {
	if first == nil do return second
	return new_clone(Code{first.first, join(first.next, second)})
}

single :: proc(operation: Operation, n := 0) -> ^Code { return new_clone(Code{{operation, n}, nil}) }

/* @Verif
with_value :: pred(s: State, e: ^Expression, n: Zahl) -> State { s{at = s.at + n, stack = &Stack{value_of(e, s.memory), s.stack}} }

// Its value is on the stack then.
computes :: pred(code: ^Code, e: ^Expression) -> bool {
	forall whole: map[int]Instruction, s: State :: is_at(whole, s.at, code) ==> reaches(whole, s, with_value(s, e, length(code)))
}
ensures computes(result, e)
*/
compile_expression :: proc(e: ^Expression) -> ^Code {
	if e == nil do return single(.Push)
	switch e.kind {
	case .Number:   return single(.Push, e.n)
	case .Variable: return single(.Load, e.n)
	case .Add, .Sub, .Mul:
		operation := Operation.Add if e.kind == .Add else Operation.Sub if e.kind == .Sub else Operation.Mul
		return join(compile_expression(e.left), join(compile_expression(e.right), single(operation)))
	}
	unreachable()
}

// @Verif ensures result == length(code)
size :: proc(code: ^Code) -> int {
	return 0 if code == nil else 1 + size(code.next)
}

/* @Verif
holds :: pred(c: ^Condition, memory: map[int]int) -> bool {
	c != nil && switch c.kind {
	case .True:    true
	case .Not:     !holds(c.a, memory)
	case .And:     holds(c.a, memory) && holds(c.b, memory)
	case .Equal:   value_of(c.x, memory) == value_of(c.y, memory)
	case .At_Most: value_of(c.x, memory) <= value_of(c.y, memory)
	}
}
moved :: pred(s: State, n: Zahl) -> State { s{at = s.at + n} }

// It jumps over the next 'offset' instructions if the condition is like 'jump_if'.
decides :: pred(code: ^Code, c: ^Condition, jump_if: bool, offset: int) -> bool {
	forall whole: map[int]Instruction, s: State :: is_at(whole, s.at, code) ==> reaches(whole, s, moved(s, length(code) + (offset if holds(c, s.memory) == jump_if else 0)))
}
ensures decides(result, c, jump_if, offset)
*/
compile_condition :: proc(c: ^Condition, jump_if: bool, offset: int) -> ^Code {
	if c == nil do return nil if jump_if else single(.Jump, offset)
	switch c.kind {
	case .True: return single(.Jump, offset) if jump_if else nil
	case .Not:  return compile_condition(c.a, !jump_if, offset)
	case .And:
		second := compile_condition(c.b, jump_if, offset)
		n := size(second)
		if jump_if do return join(compile_condition(c.a, false, n), second)
		ensure(offset <= max(int) - n)
		return join(compile_condition(c.a, false, offset + n), second)
	case .Equal, .At_Most:
		operation := Operation.Jump_If_Equal if c.kind == .Equal else Operation.Jump_If_At_Most
		if !jump_if do operation = .Jump_If_Not_Equal if c.kind == .Equal else .Jump_If_Greater
		return join(compile_expression(c.x), join(compile_expression(c.y), single(operation, offset)))
	}
	unreachable()
}

/* @Verif
// The command can get from one memory to the other one.
runs :: pred(c: ^Command, before, now: map[int]int) -> bool {
	before == now if c == nil else switch c.kind {
	case .Assign: now == before[c.variable := value_of(c.value, before)]
	case .Then:   exists m: map[int]int :: runs(c.a, before, m) && runs(c.b, m, now)
	case .If:     runs(c.a, before, now) if holds(c.test, before) else runs(c.b, before, now)
	case .While:  (exists m: map[int]int :: runs(c.a, before, m) && runs(c, m, now)) if holds(c.test, before) else before == now
	}
}
with_memory :: pred(s: State, n: Zahl, memory: map[int]int) -> State { s{at = s.at + n, memory = memory} }

// The machine does the same.
does_it :: pred(code: ^Code, c: ^Command) -> bool {
	forall whole: map[int]Instruction, s: State, m: map[int]int :: is_at(whole, s.at, code) && runs(c, s.memory, m) ==> reaches(whole, s, with_memory(s, length(code), m))
}

// The code of a loop begins with its test, and jumps back to that after its body.
loops :: lemma(whole: map[int]Instruction, c: ^Command, test, body: ^Code, n: int, s: State, m: map[int]int) {
	requires c != nil && c.kind == .While && runs(c, s.memory, m)
	requires decides(test, c.test, false, n) && n == length(body) + 1 && does_it(body, c.a)
	requires is_at(whole, s.at, test) && is_at(whole, s.at + length(test), body)
	requires whole[s.at + length(test) + length(body)].operation == .Jump && whole[s.at + length(test) + length(body)].n == -(length(test) + n)
	ensures reaches(whole, s, with_memory(s, length(test) + n, m))
}

ensures does_it(result, c)
*/
compile :: proc(c: ^Command) -> ^Code {
	if c == nil do return nil
	switch c.kind {
	case .Assign: return join(compile_expression(c.value), single(.Store, c.variable))
	case .Then:   return join(compile(c.a), compile(c.b))
	case .If:
		otherwise := compile(c.b)
		then := join(compile(c.a), single(.Jump, size(otherwise)))
		return join(compile_condition(c.test, false, size(then)), join(then, otherwise))
	case .While:
		body := compile(c.a)
		n := size(body)
		test := compile_condition(c.test, false, n + 1)
		back := size(test)
		// @Verif use forall whole: map[int]Instruction, s: State, m: map[int]int :: loops(whole, c, test, body, n + 1, s, m)
		return join(test, join(body, single(.Jump, -(back + n + 1))))
	}
	unreachable()
}

/* @Verif
// If the program ends, then the machine gets to a Halt with the same memory and an empty stack.
ensures forall whole: map[int]Instruction, before, now: map[int]int :: is_at(whole, 0, result) && runs(c, before, now) ==>
	exists s: State :: reaches(whole, State{0, nil, before}, s) && s.memory == now && s.stack == nil && whole[s.at].operation == .Halt
*/
compile_program :: proc(c: ^Command) -> ^Code { return join(compile(c), single(.Halt)) }
