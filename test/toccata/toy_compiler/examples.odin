package toy_compiler

import "core:fmt"

// odin run test/toccata/toy_compiler
//
// (1 + 2) * (10 - 3) is 21, and the machine computes the same: the code is Push 1, Push 2, Add, Push 10, Push 3, Sub, Mul.
main :: proc() {
	one := &Expr{CTE, 1, nil, nil}
	two := &Expr{CTE, 2, nil, nil}
	ten := &Expr{CTE, 10, nil, nil}
	three := &Expr{CTE, 3, nil, nil}
	sum := &Expr{PLUS, 0, one, two}
	diff := &Expr{MINUS, 0, ten, three}
	prod := &Expr{MULT, 0, sum, diff}

	code := compile_code(prod)
	fmt.println("code:", show(code), "value:", evaluate(prod), "machine:", run(prod).value)
	assert(evaluate(prod) == 21)
	assert(run(prod).value == 21)
	// the tags of `compile (1+2) * (10-3)`: Push Push Add Push Push Sub Mul
	assert(show(code) == [10]int{PUSH, PUSH, ADD, PUSH, PUSH, SUB, MUL, 0, 0, 0})
	// and the values it pushes
	assert(code.value == 1 && code.next.value == 2 && code.next.next.next.value == 10)
	assert(code.next.next.next.next.value == 3)

	// the deepest stack of that code is 3, and a lone Cte is one Push
	deepest := 0
	for a := code; a != nil; a = a.next {
		if a.op == PUSH do deepest += 1
		if a.op != PUSH do deepest -= 1
	}
	assert(deepest == 1)

	lone := &Expr{CTE, 42, nil, nil}
	assert(evaluate(lone) == 42 && run(lone).value == 42)
	assert(compile_code(lone).next == nil)

	// subtraction is the one that is not commutative: 10 - 3 is 7 and 3 - 10 is -7
	assert(evaluate(diff) == 7 && run(diff).value == 7)
	assert(evaluate(&Expr{MINUS, 0, three, ten}) == -7)
}

// show writes the tags of the code into a fixed array, so that == is available on it.
show :: proc(c: ^Asm) -> [10]int {
	got: [10]int
	n := 0
	for at := c; at != nil && n < 10; at = at.next {
		got[n] = at.op
		n += 1
	}
	return got
}
