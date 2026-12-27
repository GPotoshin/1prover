package logicgallery

/*
The gallery's Hornify algorithm.

The Why3 version raises MoreThanOnePositive when a clause has more than one positive literal.
This port returns ok = false for that case. Otherwise it builds the Horn clause
(conjunction of the negative literals) -> (the one positive literal, or false).
The scan folds the OR tree directly into the body and head. A positive Bottom
contributes false to the disjunction, so it leaves the head available.
*/

Right_Side_Kind :: enum { Proposition, Variable }

Right_Side :: struct {
	kind:        Right_Side_Kind,
	proposition: bool,
	variable:    int,
}

Conj_Pliteral_Kind :: enum { Literal, And }

Conj_Pliteral :: struct {
	kind:    Conj_Pliteral_Kind,
	literal: Cnf_Literal,
	left:    ^Conj_Pliteral,
	right:   ^Conj_Pliteral,
}

Left_Side_Kind :: enum { Top, Positive }

Left_Side :: struct {
	kind:        Left_Side_Kind,
	conjunction: ^Conj_Pliteral,
}

Basic_Horn_Clause :: struct {
	left:  ^Left_Side,
	right: ^Right_Side,
}

Horn_Clause_Kind :: enum { Basic, And }

Horn_Clause :: struct {
	kind:  Horn_Clause_Kind,
	basic: ^Basic_Horn_Clause,
	left:  ^Horn_Clause,
	right: ^Horn_Clause,
}

/* @Verif
eval_right_side :: pred(side: ^Right_Side, values: []bool) -> bool {
	side != nil && (
		side.kind == .Proposition && side.proposition ||
		side.kind == .Variable && 0 <= side.variable && side.variable < len(values) && values[side.variable])
}

eval_conj_pliteral :: pred(conjunction: ^Conj_Pliteral, values: []bool) -> bool {
	conjunction != nil && (
		conjunction.kind == .Literal && eval_cnf_literal(conjunction.literal, values) ||
		conjunction.kind == .And && eval_conj_pliteral(conjunction.left, values) && eval_conj_pliteral(conjunction.right, values))
}

eval_left_side :: pred(side: ^Left_Side, values: []bool) -> bool {
	side != nil && (
		side.kind == .Top ||
		side.kind == .Positive && eval_conj_pliteral(side.conjunction, values))
}

eval_basic_horn_clause :: pred(clause: ^Basic_Horn_Clause, values: []bool) -> bool {
	clause != nil && (!eval_left_side(clause.left, values) || eval_right_side(clause.right, values))
}

eval_horn_clause :: pred(clause: ^Horn_Clause, values: []bool) -> bool {
	clause != nil && (
		clause.kind == .Basic && eval_basic_horn_clause(clause.basic, values) ||
		clause.kind == .And && eval_horn_clause(clause.left, values) && eval_horn_clause(clause.right, values))
}

well_formed_conjunction :: pred(c: ^Conj_Pliteral) -> bool {
	c != nil && (c.kind == .Literal || well_formed_conjunction(c.left) && well_formed_conjunction(c.right))
}

well_formed_horn_clause :: pred(clause: ^Horn_Clause) -> bool {
	clause != nil && (
		clause.kind == .Basic && clause.basic != nil &&
			clause.basic.left != nil && clause.basic.right != nil &&
			(clause.basic.left.kind == .Top || well_formed_conjunction(clause.basic.left.conjunction)) ||
		clause.kind == .And && well_formed_horn_clause(clause.left) && well_formed_horn_clause(clause.right))
}
*/

// @Verif ensures result != nil && result.kind == .Proposition && result.proposition == value
horn_right_proposition :: proc(value: bool) -> ^Right_Side {
	return new_clone(Right_Side{kind = .Proposition, proposition = value})
}

// @Verif ensures result != nil && result.kind == .Variable && result.variable == index
horn_right_variable :: proc(index: int) -> ^Right_Side {
	return new_clone(Right_Side{kind = .Variable, variable = index})
}

// @Verif ensures result != nil && result.kind == .Literal && result.literal == literal
horn_conj_literal :: proc(literal: Cnf_Literal) -> ^Conj_Pliteral {
	return new_clone(Conj_Pliteral{kind = .Literal, literal = literal})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .And && result.left == left && result.right == right
horn_conj_and :: proc(left, right: ^Conj_Pliteral) -> ^Conj_Pliteral {
	return new_clone(Conj_Pliteral{kind = .And, left = left, right = right})
}

// @Verif ensures result != nil && result.kind == .Top
horn_left_top :: proc() -> ^Left_Side { return new_clone(Left_Side{kind = .Top}) }

// @Verif requires conjunction != nil
// @Verif ensures result != nil && result.kind == .Positive && result.conjunction == conjunction
horn_left_positive :: proc(conjunction: ^Conj_Pliteral) -> ^Left_Side {
	return new_clone(Left_Side{kind = .Positive, conjunction = conjunction})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.left == left && result.right == right
horn_basic_clause :: proc(left: ^Left_Side, right: ^Right_Side) -> ^Basic_Horn_Clause {
	return new_clone(Basic_Horn_Clause{left = left, right = right})
}

// @Verif requires basic != nil
// @Verif ensures result != nil && result.kind == .Basic && result.basic == basic
horn_basic :: proc(basic: ^Basic_Horn_Clause) -> ^Horn_Clause {
	return new_clone(Horn_Clause{kind = .Basic, basic = basic})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .And && result.left == left && result.right == right
horn_and :: proc(left, right: ^Horn_Clause) -> ^Horn_Clause {
	return new_clone(Horn_Clause{kind = .And, left = left, right = right})
}

// A nil conjunction denotes true, a missing head denotes false. Descend left to right,
// extending the conjunction as we go. This needs no scratch buffer or literal limit.
/* @Verif
has_positive :: pred(c: ^Clause_CNF) -> bool {
	c != nil && (c.kind == .Literal && c.literal.kind == .Variable ||
		c.kind == .Or && (has_positive(c.left) || has_positive(c.right)))
}

is_horn_clause :: pred(c: ^Clause_CNF) -> bool {
	c != nil && (c.kind != .Or || is_horn_clause(c.left) && is_horn_clause(c.right) &&
		!(has_positive(c.left) && has_positive(c.right)))
}

is_horn :: pred(phi: ^Formula_CNF) -> bool {
	phi != nil && (is_horn_clause(phi.clause) if phi.kind == .Clause else is_horn(phi.left) && is_horn(phi.right))
}

scan_value :: pred(negative: ^Conj_Pliteral, positive: ^Right_Side, values: []bool) -> bool {
	negative != nil && !eval_conj_pliteral(negative, values) || eval_right_side(positive, values)
}
*/

/* @Verif
requires well_formed_clause_cnf(clause)
requires negative == nil || well_formed_conjunction(negative)
ensures ok && left != nil ==> well_formed_conjunction(left)
ensures ok == (is_horn_clause(clause) && (positive == nil || !has_positive(clause)))
ensures ok ==> (right != nil) == (positive != nil || has_positive(clause))
ensures ok ==> scan_value(left, right, values) == (scan_value(negative, positive, values) || eval_clause_cnf(clause, values))
*/
flatten_clause :: proc(
	clause: ^Clause_CNF, negative: ^Conj_Pliteral, positive: ^Right_Side, values: []bool,
) -> (left: ^Conj_Pliteral, right: ^Right_Side, ok: bool) {
	switch clause.kind {
	case .Literal:
		if clause.literal.kind == .Bottom do return negative, positive, true
		if positive != nil do return nil, nil, false
		return negative, horn_right_variable(clause.literal.variable), true
	case .Negated_Literal:
		part := horn_conj_literal(clause.literal)
		if negative == nil do return part, positive, true
		return horn_conj_and(negative, part), positive, true
	case .Or:
		l, r, accepted := flatten_clause(clause.left, negative, positive, values)
		if !accepted do return nil, nil, false
		return flatten_clause(clause.right, l, r, values)
	}
	return nil, nil, false
}

/* @Verif
requires well_formed_formula_cnf(phi)
ensures ok == is_horn(phi)
ensures ok ==> well_formed_horn_clause(result)
ensures ok ==> eval_horn_clause(result, values) == eval_formula_cnf(phi, values)
*/
hornify_formula :: proc(phi: ^Formula_CNF, values: []bool) -> (result: ^Horn_Clause, ok: bool) {
	switch phi.kind {
	case .Clause:
		negative, positive, accepted := flatten_clause(phi.clause, nil, nil, values)
		if !accepted do return nil, false
		left := horn_left_top() if negative == nil else horn_left_positive(negative)
		right := horn_right_proposition(false) if positive == nil else positive
		return horn_basic(horn_basic_clause(left, right)), true
	case .And:
		left, left_ok := hornify_formula(phi.left, values)
		if !left_ok do return nil, false
		right, right_ok := hornify_formula(phi.right, values)
		if !right_ok do return nil, false
		return horn_and(left, right), true
	}
	return nil, false
}

// Concrete counterpart of eval_horn_clause, for runtime tests.
// @Verif ensures result == eval_right_side(side, values)
eval_right_side_value :: proc(side: ^Right_Side, values: []bool) -> bool {
	if side == nil do return false
	if side.kind == .Variable do return 0 <= side.variable && side.variable < len(values) && values[side.variable]
	return side.proposition
}

// @Verif ensures result == eval_conj_pliteral(conjunction, values)
eval_conj_pliteral_value :: proc(conjunction: ^Conj_Pliteral, values: []bool) -> bool {
	if conjunction == nil do return false
	if conjunction.kind == .Literal do return eval_cnf_literal_value(conjunction.literal, values)
	return eval_conj_pliteral_value(conjunction.left, values) && eval_conj_pliteral_value(conjunction.right, values)
}

// @Verif ensures result == eval_left_side(side, values)
eval_left_side_value :: proc(side: ^Left_Side, values: []bool) -> bool {
	if side == nil do return false
	if side.kind == .Top do return true
	return eval_conj_pliteral_value(side.conjunction, values)
}

// @Verif ensures result == eval_basic_horn_clause(clause, values)
eval_basic_horn_clause_value :: proc(clause: ^Basic_Horn_Clause, values: []bool) -> bool {
	if clause == nil do return false
	return !eval_left_side_value(clause.left, values) || eval_right_side_value(clause.right, values)
}

// @Verif ensures result == eval_horn_clause(clause, values)
eval_horn_clause_value :: proc(clause: ^Horn_Clause, values: []bool) -> bool {
	if clause == nil do return false
	if clause.kind == .Basic do return eval_basic_horn_clause_value(clause.basic, values)
	return eval_horn_clause_value(clause.left, values) && eval_horn_clause_value(clause.right, values)
}
