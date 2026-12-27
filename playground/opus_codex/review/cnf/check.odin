package cnf_check

import "core:fmt"
import g "../../../../test/logicgallery"

// Evaluate the output directly. Visit both children even if the first decides the result.
clause_value :: proc(c: ^g.Clause_CNF, a: []bool) -> bool {
	assert(c != nil)
	if c.kind == .Or {
		left, right := clause_value(c.left, a), clause_value(c.right, a)
		return left || right
	}
	i := c.literal.variable
	value := c.literal.kind == .Variable && 0 <= i && i < len(a) && a[i]
	return !value if c.kind == .Negated_Literal else value
}

cnf_value :: proc(f: ^g.Formula_CNF, a: []bool) -> bool {
	assert(f != nil)
	if f.kind == .Clause do return clause_value(f.clause, a)
	left, right := cnf_value(f.left, a), cnf_value(f.right, a)
	return left && right
}

positive_count :: proc(c: ^g.Clause_CNF) -> int {
	if c.kind == .Or do return positive_count(c.left) + positive_count(c.right)
	return 1 if c.kind == .Literal && c.literal.kind == .Variable else 0
}

horn_shape :: proc(f: ^g.Formula_CNF) -> bool {
	if f.kind == .Clause do return positive_count(f.clause) <= 1
	return horn_shape(f.left) && horn_shape(f.right)
}

main :: proc() {
	// All formula trees of height at most two over these leaves.
	// A negative variable and a short assignment exercise the total lookup rule.
	forms: [dynamic]^g.Formula
	defer delete(forms)
	append(&forms, g.proposition(false), g.proposition(true), g.variable(-1), g.variable(0), g.variable(1))
	leaves := len(forms)
	for a in 0..<leaves {
		append(&forms, g.negation(forms[a]))
		for b in 0..<leaves {
			x, y := forms[a], forms[b]
			append(&forms, g.conjunction(x, y), g.disjunction(x, y), g.implication(x, y))
		}
	}
	Stats :: struct { pairs, horn: int }
	checked: Stats
	check :: proc(f: ^g.Formula, checked: ^Stats) {
		// Freeze one output and vary the assignment independently of the witness
		// passed to conversion. Check the rules against the source truth table.
		frozen := g.convert_to_cnf(f, nil)
		horn, ok := g.hornify_formula(frozen, nil)
		assert(ok == horn_shape(frozen))
		satisfiable := false
		for n in 0..=2 {
			for mask in 0..<(1 << uint(n)) {
				bits := [2]bool{mask & 1 != 0, mask & 2 != 0}
				a := bits[:n]
				expected := g.evaluate_formula(f, a)
				actual := cnf_value(g.convert_to_cnf(f, a), a)
				if actual != expected do fmt.eprintfln("case %d, assignment %v, expected %v, got %v", checked.pairs, a, expected, actual)
				assert(actual == expected)
				assert(cnf_value(frozen, a) == expected)
				assert(g.evaluate_formula(g.assign_formula(f, a), nil) == expected)
				if ok do assert(g.eval_horn_clause_value(horn, a) == expected)
				if n == 2 && expected do satisfiable = true
				checked.pairs += 1
			}
		}
		if ok {
			entries := g.prepend_entries(horn, nil, nil)
			assert(g.horn_satisfiable(entries) == satisfiable)
			checked.horn += 1
		}
	}
	context.allocator = context.temp_allocator
	for x, i in forms {
		defer free_all(context.temp_allocator)
		check(x, &checked)
		if i >= leaves do check(g.negation(x), &checked)
		for y, j in forms {
			if i < leaves && j < leaves do continue
			check(g.conjunction(x, y), &checked)
			check(g.disjunction(x, y), &checked)
			check(g.implication(x, y), &checked)
		}
	}
	assert(checked.pairs == 21765 * 7)
	fmt.printfln("%d formula/assignment pairs agree, %d Horn decisions agree", checked.pairs, checked.horn)
}
