package double_wp

import "core:fmt"

// The Why3 example double_wp: a compiler from a small language with assignment, if and while to a stack machine, proved
// to be right twice, once by weakest preconditions on the code it produces and once on the source. Here that machine is
// written out and run on what the compiler produces, with four variables.
// odin run test/toccata/double_wp

// The machine of the clauses: instructions in a row, a stack, and the memory. It stops at Halt.
machine :: proc(code: ^Code, memory: []int) -> (halted: bool) {
	instructions: [dynamic]Instruction
	defer delete(instructions)
	for c := code; c != nil; c = c.next do append(&instructions, c.first)

	stack: [dynamic]int
	defer delete(stack)

	at := 0
	for at < len(instructions) {
		i := instructions[at]
		#partial switch i.operation {
		case .Push:
			append(&stack, i.n)
			at += 1
		case .Load:
			append(&stack, memory[i.n])
			at += 1
		case .Store:
			memory[i.n] = stack[len(stack) - 1]
			pop(&stack)
			at += 1
		case .Add, .Sub, .Mul:
			y, x := stack[len(stack) - 1], stack[len(stack) - 2]
			pop(&stack)
			pop(&stack)
			append(&stack, x + y if i.operation == .Add else x - y if i.operation == .Sub else x * y)
			at += 1
		case .Jump:
			at += 1 + i.n
		case .Jump_If_Equal, .Jump_If_Not_Equal, .Jump_If_At_Most, .Jump_If_Greater:
			y, x := stack[len(stack) - 1], stack[len(stack) - 2]
			pop(&stack)
			pop(&stack)
			yes := x == y if i.operation == .Jump_If_Equal else x != y if i.operation == .Jump_If_Not_Equal else x <= y if i.operation == .Jump_If_At_Most else x > y
			at += 1 + (i.n if yes else 0)
		case .Halt:
			return true
		}
	}
	return false
}

main :: proc() {
	// x := 7; y := x * 6 - 2
	seven := Expression{.Number, 7, nil, nil}
	assign_seven := Command{.Assign, 0, &seven, nil, nil, nil}
	x, six, two := Expression{.Variable, 0, nil, nil}, Expression{.Number, 6, nil, nil}, Expression{.Number, 2, nil, nil}
	times := Expression{.Mul, 0, &x, &six}
	minus := Expression{.Sub, 0, &times, &two}
	assign_value := Command{.Assign, 1, &minus, nil, nil, nil}
	straight := Command{.Then, 0, nil, nil, &assign_seven, &assign_value}

	memory: [4]int
	assert(machine(compile_program(&straight), memory[:]))
	fmt.println("x := 7; y := x * 6 - 2 gives", memory[0], memory[1], "in", size(compile_program(&straight)), "instructions")
	assert(memory[0] == 7 && memory[1] == 40)
	assert(size(compile_program(&straight)) == 9) // push 7, store, load, push 6, mul, push 2, sub, store, halt

	// while 1 <= y do y := y - 2, on top of the same two assignments: 40, 38, ... down to 0
	y := Expression{.Variable, 1, nil, nil}
	one, two_again := Expression{.Number, 1, nil, nil}, Expression{.Number, 2, nil, nil}
	test := Condition{.At_Most, nil, nil, &one, &y} // 1 <= y says y > 0, and the loop is left when that fails
	step := Expression{.Sub, 0, &y, &two_again}
	body := Command{.Assign, 1, &step, nil, nil, nil}
	loop := Command{.While, 0, nil, &test, &body, nil}
	program := Command{.Then, 0, nil, nil, &straight, &loop}

	memory = [4]int{}
	assert(machine(compile_program(&program), memory[:]))
	fmt.println("then while 1 <= y do y := y - 2 leaves y =", memory[1])
	assert(memory[0] == 7) // the loop only touches y
	assert(memory[1] == 0) // 40, 38, ..., 2, 0

	// A condition that never holds jumps over the whole then branch instead of doing it.
	always := Condition{.True, nil, nil, nil, nil}
	never_holds := Condition{.Not, &always, nil, nil, nil}
	never := Command{.If, 0, nil, &never_holds, &Command{.Assign, 1, &seven, nil, nil, nil}, nil}
	memory = [4]int{}
	assert(machine(compile_program(&never), memory[:]))
	assert(memory[1] == 0) // not .True, so the assignment in the branch is jumped over
}
