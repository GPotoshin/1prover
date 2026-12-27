package logicgallery

/*
The gallery's BoolSet / PropositionalFormulaSet theory.

A finite set of propositional literals is a []Cnf_Literal. The predicates below are the two
evaluation functions from the gallery: a positive set is the conjunction of its literals, and a
negative set is the conjunction of their negations. The universal conditions also cover the empty set.
*/

/* @Verif
eval_positive_set :: pred(set: []Cnf_Literal, values: []bool) -> bool {
	forall i in 0..<len(set) :: eval_cnf_literal(set[i], values)
}

eval_negative_set :: pred(set: []Cnf_Literal, values: []bool) -> bool {
	forall i in 0..<len(set) :: !eval_cnf_literal(set[i], values)
}
*/

// @Verif ensures result == eval_cnf_literal(literal, values)
eval_cnf_literal_value :: proc(literal: Cnf_Literal, values: []bool) -> bool {
	if literal.kind != .Variable do return false
	return 0 <= literal.variable && literal.variable < len(values) && values[literal.variable]
}

// @Verif ensures result == eval_positive_set(set, values)
eval_positive_set_proc :: proc(set: []Cnf_Literal, values: []bool) -> bool {
	for i in 0..<len(set) {
		if !eval_cnf_literal_value(set[i], values) do return false
	}
	return true
}

// @Verif ensures result == eval_negative_set(set, values)
eval_negative_set_proc :: proc(set: []Cnf_Literal, values: []bool) -> bool {
	for i in 0..<len(set) {
		if eval_cnf_literal_value(set[i], values) do return false
	}
	return true
}

// @Verif ensures result == (exists i in 0..<len(set) :: set[i] == literal)
set_contains :: proc(set: []Cnf_Literal, literal: Cnf_Literal) -> bool {
	for element in set do if element == literal do return true
	return false
}

// @Verif ensures result == (exists i in 0..<len(set) :: set[i] == literal)
// @Verif ensures result == false ==> forall i in 0..<len(set) :: set[i] != literal
set_contains_complete :: proc(set: []Cnf_Literal, literal: Cnf_Literal) -> bool {
	for i in 0..<len(set) {
		if set[i] == literal do return true
	}
	return false
}
