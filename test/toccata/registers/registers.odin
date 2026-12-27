package registers

/*
Three compilers for additions on a machine with registers and a stack, translated from the Why3 proof "Register allocation"
by Martin Clochard: https://toccata.gitlabpages.inria.fr/toccata/gallery/register_allocation.en.html

The first one uses as many registers as it likes, the second one has only 'count' of them and saves one on the stack if it
runs out, and the third one begins with the side that needs more registers, so that it saves less often.
*/

Variable :: struct { address: int } // what is in memory there
Negation :: struct { of: Expression }
Sum :: struct { left, right: Expression }

Expression :: union {
	Variable,
	^Negation,
	^Sum,
}

Operation :: enum {
	Load,   // register 'to' = memory at 'from'
	Negate, // 'to' = -'to'
	Add,    // 'to' = 'from' + 'to'
	Push,   // puts 'from' on the stack
	Pop,    // takes 'to' from the stack, nothing happens if that is empty
}

Instruction :: struct {
	operation: Operation,
	from: int,
	to: int,
}

Code :: struct {
	first: Instruction,
	next: ^Code,
}

// What they mean

/* @Verif
Stack :: struct {
	top: int,
	below: ^Stack,
}

State :: struct {
	memory: map[int]int,
	registers: map[int]int,
	stack: ^Stack,
}

value_of :: pred(memory: map[int]int, e: Expression) -> int {
	switch part in e {
	case Variable:  memory[part.address]
	case ^Negation: int(-value_of(memory, part.of))
	case ^Sum:      int(value_of(memory, part.left) + value_of(memory, part.right))
	case nil:       0
	}
}

// There is no nil where something belongs.
is_complete :: pred(e: Expression) -> bool {
	switch part in e {
	case Variable:  true
	case ^Negation: part != nil && is_complete(part.of)
	case ^Sum:      part != nil && is_complete(part.left) && is_complete(part.right)
	case nil:       false
	}
}

after :: pred(i: Instruction, s: State) -> State {
	switch i.operation {
	case .Load:   s{registers = s.registers[i.to := s.memory[i.from]]}
	case .Negate: s{registers = s.registers[i.to := -s.registers[i.to]]}
	case .Add:    s{registers = s.registers[i.to := s.registers[i.from] + s.registers[i.to]]}
	case .Push:   s{stack = &Stack{s.registers[i.from], s.stack}}
	case .Pop:    s if s.stack == nil else s{registers = s.registers[i.to := s.stack.top], stack = s.stack.below}
	}
}

run :: pred(code: ^Code, s: State) -> State {
	s if code == nil else run(code.next, after(code.first, s))
}

// The value is in register r, and nothing below it or anywhere else has changed.
computes :: pred(code: ^Code, e: Expression, r: int) {
	forall s: State :: is_computed(s, run(code, s), e, r)
}

is_computed :: pred(before, now: State, e: Expression, r: int) {
	now.memory == before.memory && now.stack == before.stack && now.registers[r] == value_of(before.memory, e) &&
	(forall other: int :: other < r ==> now.registers[other] == before.registers[other])
}
*/

/* @Verif
// It only uses the registers from 0 to count - 1.
stays_below :: pred(code: ^Code, count: int) {
	code == nil || (code.first.operation == .Load || code.first.from in 0..<count) && code.first.to in 0..<count && stays_below(code.next, count)
}

ensures forall s: State :: run(result, s) == run(second, run(first, s))
ensures forall count: int :: stays_below(result, count) == (stays_below(first, count) && stays_below(second, count))
*/
join :: proc(first, second: ^Code) -> ^Code {
	if first == nil do return second
	return new_clone(Code{first.first, join(first.next, second)})
}

single :: proc(operation: Operation, from, to: int) -> ^Code {
	return new_clone(Code{Instruction{operation, from, to}, nil})
}

/* @Verif
requires is_complete(e)
ensures computes(result, e, r)
*/
compile :: proc(e: Expression, r: int) -> ^Code {
	switch part in e {
	case Variable:  return single(.Load, part.address, r)
	case ^Negation: return join(compile(part.of, r), single(.Negate, r, r))
	case ^Sum:
		ensure(r < max(int))
		return join(compile(part.left, r), join(compile(part.right, r + 1), single(.Add, r + 1, r)))
	}
	unreachable()
}

/* @Verif
requires is_complete(e) && 0 <= r && r < count && count >= 2
ensures computes(result, e, r) && stays_below(result, count)
*/
compile_for :: proc(e: Expression, r, count: int) -> ^Code {
	switch part in e {
	case Variable:  return single(.Load, part.address, r)
	case ^Negation: return join(compile_for(part.of, r, count), single(.Negate, r, r))
	case ^Sum:
		return add(compile_for(part.left, min(r, count - 2), count), compile_for(part.right, min(r + 1, count - 1), count), r, count)
	}
	unreachable()
}

// The sum of what two pieces of code calculate, the first one into register r and the second one into the next. If there is no next
// one then they use the last two, and what is in the one before the last is saved.
add :: proc(left, right: ^Code, r, count: int) -> ^Code {
	if r < count - 1 do return join(left, join(right, single(.Add, r + 1, r)))
	last := count - 1
	return join(single(.Push, last - 1, 0), join(left, join(right, join(single(.Add, last - 1, last), single(.Pop, 0, last - 1)))))
}

// How many registers it takes without saving any
needed :: proc(e: Expression) -> int {
	#partial switch part in e {
	case Variable:  return 1
	case ^Negation: return needed(part.of) if part != nil else 0
	case ^Sum:
		if part == nil do return 0
		left, right := needed(part.left), needed(part.right)
		ensure(left < max(int))
		return left + 1 if left == right else max(left, right)
	}
	return 0
}

/* @Verif
requires is_complete(e) && 0 <= r && r < count && count >= 2
ensures computes(result, e, r) && stays_below(result, count)
*/
compile_best :: proc(e: Expression, r, count: int) -> ^Code {
	switch part in e {
	case Variable:  return single(.Load, part.address, r)
	case ^Negation: return join(compile_best(part.of, r, count), single(.Negate, r, r))
	case ^Sum:
		first, second := part.left, part.right
		if needed(first) < needed(second) do first, second = second, first
		return add(compile_best(first, min(r, count - 2), count), compile_best(second, min(r + 1, count - 1), count), r, count)
	}
	unreachable()
}
