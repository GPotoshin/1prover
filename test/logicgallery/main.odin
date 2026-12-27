package logicgallery

import "core:fmt"

main :: proc() {
	values := []bool{true, false, true}
	expression := implication(variable(0), conjunction(variable(1), negation(variable(2))))
	assert(evaluate_formula(expression, values) == false)

	assigned := assign_formula(expression, values)
	assert(assigned != nil)
	assert(evaluate_formula(assigned, []bool{}) == false)

	// CNF conversion preserves the value for every tested assignment.
	for mask in 0..<8 {
		assignment := []bool{mask & 1 != 0, mask & 2 != 0, mask & 4 != 0}
		cnf := convert_to_cnf(expression, assignment)
		assert(eval_formula_cnf_value(cnf, assignment) == evaluate_formula(expression, assignment))
	}

	// Hornify: !x0 or x1 is the Horn clause x0 -> x1.
	clause := clause_or(clause_negated_literal(cnf_variable_literal(0)), clause_literal(cnf_variable_literal(1)))
	cnf_clause_formula := cnf_clause(clause)
	horn, horn_ok := hornify_formula(cnf_clause_formula, values)
	assert(horn_ok)
	assert(eval_horn_clause_value(horn, values) == eval_formula_cnf_value(cnf_clause_formula, values))

	// A clause with two positive literals is not Horn.
	two_positive := cnf_clause(clause_or(clause_literal(cnf_variable_literal(0)), clause_literal(cnf_variable_literal(1))))
	_, two_positive_ok := hornify_formula(two_positive, values)
	assert(!two_positive_ok)

	assert(!horn_satisfiable(make_horn_example()))
	assert(horn_satisfiable(make_horn_satisfiable_example()))
	check_long_chain()
	check_small_models()
	check_horn_conversion()
	fmt.println("logicgallery: ok")
}

// A concrete Horn example: Top -> x, x -> y, y -> Bot is unsatisfiable.
make_horn_example :: proc() -> ^Horn_Entry {
	first := horn_entry(nil, horn_right_variable(0), nil)
	second := horn_entry(atomic_list(atomic_variable(0), nil), horn_right_variable(1), first)
	third := horn_entry(atomic_list(atomic_variable(1), nil), horn_right_proposition(false), second)
	return third
}

// A satisfiable variant: Top -> x, x -> y.
make_horn_satisfiable_example :: proc() -> ^Horn_Entry {
	first := horn_entry(nil, horn_right_variable(0), nil)
	second := horn_entry(atomic_list(atomic_variable(0), nil), horn_right_variable(1), first)
	return second
}

// A reverse-ordered chain derives just one new fact per pass in the original loop.
// After 64 passes all facts hold, but the constraint is only seen on pass 65.
check_long_chain :: proc() {
	entries := horn_entry(nil, horn_right_variable(0), nil)
	for i in 1..<64 {
		body := atomic_list(atomic_variable(i-1), nil)
		entries = horn_entry(body, horn_right_variable(i), entries)
	}
	assert(horn_satisfiable(entries))
	constraint := horn_entry(atomic_list(atomic_variable(63), nil), horn_right_proposition(false), entries)
	assert(!horn_satisfiable(constraint))
}

// All subsets of the twelve rules on two variables. Each body is a subset of {x, y}
// and each head is false, x or y. Compare propagation with the four-row truth table.
check_small_models :: proc() {
	context.allocator = context.temp_allocator
	for rules in 0..<(1 << 12) {
		defer free_all(context.temp_allocator)
		entries: ^Horn_Entry
		possible := 0b1111
		for i in 0..<12 {
			if rules & (1 << uint(i)) == 0 do continue
			body: ^Atomic_List
			matches := 0b1111
			if i / 3 & 1 != 0 {
				body = atomic_list(atomic_variable(0), body)
				matches &= 0b1010
			}
			if i / 3 & 2 != 0 {
				body = atomic_list(atomic_variable(1), body)
				matches &= 0b1100
			}
			head := i % 3
			conclusion := horn_right_proposition(false) if head == 0 else horn_right_variable(head-1)
			entries = horn_entry(body, conclusion, entries)
			truth := [3]int{0, 0b1010, 0b1100}
			possible &~= matches &~ truth[head]
		}
		assert(horn_satisfiable(entries) == (possible != 0))
	}
}

check_horn_conversion :: proc() {
	// Bottom contributes no positive variable. A long disjunction still has one head.
	x, y := cnf_variable_literal(0), cnf_variable_literal(1)
	disj := clause_or(clause_literal(cnf_bottom_literal()), clause_literal(y))
	for _ in 0..<65 do disj = clause_or(clause_negated_literal(x), disj)
	formula := cnf_and(cnf_clause(disj), cnf_clause(clause_literal(x)))
	for mask in 0..<4 {
		values := []bool{mask & 1 != 0, mask & 2 != 0}
		horn, ok := hornify_formula(formula, values)
		assert(ok)
		assert(eval_horn_clause_value(horn, values) == (mask == 3))
		entries := prepend_entries(horn, nil, values)
		assert(horn_satisfiable(entries))
		ban_y := horn_entry(atomic_list(atomic_variable(1), nil), horn_right_proposition(false), entries)
		assert(!horn_satisfiable(ban_y))
	}

	assert(horn_satisfiable(nil))
	assert(!horn_satisfiable(horn_entry(nil, horn_right_variable(-1), nil)))
	assert(horn_satisfiable(horn_entry(atomic_list(atomic_bot(), nil), horn_right_proposition(false), nil)))
	assert(!horn_satisfiable(horn_entry(atomic_list(atomic_top(), nil), horn_right_proposition(false), nil)))
}
