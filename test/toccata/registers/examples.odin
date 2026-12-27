package registers

import "core:fmt"
import "core:math/rand"

// The machine for real, to see that the preds say what is meant. Returns what is in register 0 and how much was saved.
execute :: proc(code: ^Code, memory: []int, registers: []int) -> (value, saved: int) {
	stack: [dynamic]int
	defer delete(stack)
	for c := code; c != nil; c = c.next {
		from, to := c.first.from, c.first.to
		switch c.first.operation {
		case .Load:   registers[to] = memory[from]
		case .Negate: registers[to] = -registers[to]
		case .Add:    registers[to] += registers[from]
		case .Push:
			append(&stack, registers[from])
			saved += 1
		case .Pop: if len(stack) > 0 do registers[to] = pop(&stack)
		}
	}
	return registers[0], saved
}

random_expression :: proc(depth: int) -> Expression {
	if depth == 0 || rand.int_max(8) == 0 do return Variable{rand.int_max(4)}
	if rand.int_max(4) == 0 do return new_clone(Negation{random_expression(depth - 1)})
	return new_clone(Sum{random_expression(depth - 1), random_expression(depth - 1)})
}

evaluate :: proc(e: Expression, memory: []int) -> int {
	switch part in e {
	case Variable:  return memory[part.address]
	case ^Negation: return -evaluate(part.of, memory)
	case ^Sum:      return evaluate(part.left, memory) + evaluate(part.right, memory)
	}
	return 0
}

main :: proc() {
	context.allocator = context.temp_allocator
	memory := []int{3, 14, max(int), -7}
	saved, saved_best := 0, 0
	for _ in 0..<1000 {
		e := random_expression(8)
		right := evaluate(e, memory)
		value, _ := execute(compile(e, 0), memory, make([]int, 100))
		assert(value == right)
		for count in 2..=5 {
			value_for, some := execute(compile_for(e, 0, count), memory, make([]int, count))
			value_best, fewer := execute(compile_best(e, 0, count), memory, make([]int, count))
			assert(value_for == right && value_best == right)
			saved += some
			saved_best += fewer
		}
	}
	fmt.println("all of them are right, and", saved, "registers were saved, or only", saved_best, "with the better order")
}
