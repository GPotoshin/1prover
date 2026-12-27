package defunctionalization

import "core:fmt"

// odin run test/toccata/defunctionalization
main :: proc() {
	// Why3's test: the five programs are 0, 4, -1, 1 and 11, directly and by the machine.
	direct := [5]int{interpret_0(p0()), interpret_0(p1()), interpret_0(p2()), interpret_0(p3()), interpret_0(p4())}
	machine := [5]int{interpret_2(p0()), interpret_2(p1()), interpret_2(p2()), interpret_2(p3()), interpret_2(p4())}
	assert(direct == [5]int{0, 4, -1, 1, 11})
	assert(machine == direct)

	// The goal eval_p3 of the original: (7 - 2) - (10 - 6) is 1.
	assert(interpret_0(p3()) == 1 && interpret_2(p3()) == 1)

	// The machine can also be started on a continuation of its own: 10 - 6 is 4, and 20 minus 4 is 16.
	assert(continue_2(a2(20, new_clone(Cont{kind = .I})), interpret_0(p1())) == 16)
	assert(eval_2(p1(), a2(20, new_clone(Cont{kind = .I}))) == 16)
	// An A1 is still to be subtracted afterwards: p3 is 1, and 1 - 3 is -2.
	assert(eval_2(p3(), a1(cte(3), new_clone(Cont{kind = .I}))) == -2)

	// A difference to the left of a difference: (20 - 3) - 4 is 13, and 13 - 5 is 8.
	left := sub(sub(sub(cte(20), cte(3)), cte(4)), cte(5))
	assert(interpret_0(left) == 8 && interpret_2(left) == 8)

	// 10 - (4 - (7 - 2)) is 10 - (4 - 5), so 11 -- the machine walks down the right side here.
	right := sub(cte(10), sub(cte(4), sub(cte(7), cte(2))))
	assert(interpret_0(right) == 11 && interpret_2(right) == 11)

	// Both semantics give the same number for every depth, and a chain of constants keeps its sum.
	deep := cte(100)
	for n in 1..=20 {
		deep = sub(deep, cte(n))
		assert(interpret_0(deep) == interpret_2(deep))
	}
	assert(interpret_0(deep) == 100 - 210 && interpret_2(deep) == -110)

	// A constant inside a difference that is subtracted again still comes out right.
	mixed := sub(sub(cte(3), cte(8)), sub(cte(2), cte(9)))
	assert(interpret_0(mixed) == 2 && interpret_2(mixed) == 2)

	fmt.println("ok")
}
