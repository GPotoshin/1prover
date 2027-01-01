package logicgallery

/*
The gallery's ConjunctiveNormalForm theory and the T module of the cnf page.

The Why3 datatypes are represented by tagged structs with pointers. Evaluation is total: a
literal outside the assignment slice is false. For well-formed formulas this is the same as the
Why3 function, and it lets the proofs state the semantics without a partial function.
*/

Cnf_Literal_Kind :: enum { Bottom, Variable }

Cnf_Literal :: struct {
	kind:     Cnf_Literal_Kind,
	variable: int,
}

Formula_With_Implication_Kind :: enum { Literal, And, Or, Negation }

Formula_With_Implication :: struct {
	kind:    Formula_With_Implication_Kind,
	literal: Cnf_Literal,
	left:    ^Formula_With_Implication,
	right:   ^Formula_With_Implication,
}

Formula_NNF_Kind :: enum { Literal, Negated_Literal, And, Or }

Formula_NNF :: struct {
	kind:    Formula_NNF_Kind,
	literal: Cnf_Literal,
	left:    ^Formula_NNF,
	right:   ^Formula_NNF,
}

Clause_CNF_Kind :: enum { Literal, Negated_Literal, Or }

Clause_CNF :: struct {
	kind:    Clause_CNF_Kind,
	literal: Cnf_Literal,
	left:    ^Clause_CNF,
	right:   ^Clause_CNF,
}

Formula_CNF_Kind :: enum { Clause, And }

Formula_CNF :: struct {
	kind:   Formula_CNF_Kind,
	clause: ^Clause_CNF,
	left:   ^Formula_CNF,
	right:  ^Formula_CNF,
}

/* @Verif
well_formed_formula :: pred(expression: ^Formula) -> bool {
	expression != nil && (
		expression.kind == .Proposition ||
		expression.kind == .Variable ||
		expression.kind == .Negation && well_formed_formula(expression.left) ||
		(expression.kind == .Conjunction || expression.kind == .Disjunction || expression.kind == .Implication) &&
			well_formed_formula(expression.left) && well_formed_formula(expression.right))
}

well_formed_formula_with_implication :: pred(phi: ^Formula_With_Implication) -> bool {
	phi != nil && (
		phi.kind == .Literal ||
		phi.kind == .Negation && well_formed_formula_with_implication(phi.left) ||
		(phi.kind == .And || phi.kind == .Or) &&
			well_formed_formula_with_implication(phi.left) && well_formed_formula_with_implication(phi.right))
}

well_formed_formula_nnf :: pred(phi: ^Formula_NNF) -> bool {
	phi != nil && (
		phi.kind == .Literal || phi.kind == .Negated_Literal ||
		(phi.kind == .And || phi.kind == .Or) && well_formed_formula_nnf(phi.left) && well_formed_formula_nnf(phi.right))
}

well_formed_clause_cnf :: pred(phi: ^Clause_CNF) -> bool {
	phi != nil && (
		phi.kind == .Literal || phi.kind == .Negated_Literal ||
		phi.kind == .Or && well_formed_clause_cnf(phi.left) && well_formed_clause_cnf(phi.right))
}

well_formed_formula_cnf :: pred(phi: ^Formula_CNF) -> bool {
	phi != nil && (
		phi.kind == .Clause && well_formed_clause_cnf(phi.clause) ||
		phi.kind == .And && well_formed_formula_cnf(phi.left) && well_formed_formula_cnf(phi.right))
}

eval_cnf_literal :: pred(literal: Cnf_Literal, values: []bool) -> bool {
	literal.kind == .Variable && 0 <= literal.variable && literal.variable < len(values) && values[literal.variable]
}

eval_formula_with_implication :: pred(phi: ^Formula_With_Implication, values: []bool) -> bool {
	phi != nil && (
		phi.kind == .Literal && eval_cnf_literal(phi.literal, values) ||
		phi.kind == .And && eval_formula_with_implication(phi.left, values) && eval_formula_with_implication(phi.right, values) ||
		phi.kind == .Or && (eval_formula_with_implication(phi.left, values) || eval_formula_with_implication(phi.right, values)) ||
		phi.kind == .Negation && !eval_formula_with_implication(phi.left, values))
}

eval_formula_nnf :: pred(phi: ^Formula_NNF, values: []bool) -> bool {
	phi != nil && (
		phi.kind == .Literal && eval_cnf_literal(phi.literal, values) ||
		phi.kind == .Negated_Literal && !eval_cnf_literal(phi.literal, values) ||
		phi.kind == .And && eval_formula_nnf(phi.left, values) && eval_formula_nnf(phi.right, values) ||
		phi.kind == .Or && (eval_formula_nnf(phi.left, values) || eval_formula_nnf(phi.right, values)))
}

eval_clause_cnf :: pred(phi: ^Clause_CNF, values: []bool) -> bool {
	phi != nil && (
		phi.kind == .Literal && eval_cnf_literal(phi.literal, values) ||
		phi.kind == .Negated_Literal && !eval_cnf_literal(phi.literal, values) ||
		phi.kind == .Or && (eval_clause_cnf(phi.left, values) || eval_clause_cnf(phi.right, values)))
}

eval_formula_cnf :: pred(phi: ^Formula_CNF, values: []bool) -> bool {
	phi != nil && (
		phi.kind == .Clause && eval_clause_cnf(phi.clause, values) ||
		phi.kind == .And && eval_formula_cnf(phi.left, values) && eval_formula_cnf(phi.right, values))
}

size_formula_with_implication :: func(phi: ^Formula_With_Implication) -> Nat {
	0 if phi == nil else
	1 if phi.kind == .Literal else
	1 + size_formula_with_implication(phi.left) + size_formula_with_implication(phi.right)
}

size_formula_nnf :: func(phi: ^Formula_NNF) -> Nat {
	0 if phi == nil else
	1 if phi.kind == .Literal || phi.kind == .Negated_Literal else
	1 + size_formula_nnf(phi.left) + size_formula_nnf(phi.right)
}

size_clause_cnf :: func(phi: ^Clause_CNF) -> Nat {
	0 if phi == nil else
	1 if phi.kind == .Literal else
	2 if phi.kind == .Negated_Literal else
	1 + size_clause_cnf(phi.left) + size_clause_cnf(phi.right)
}

size_formula_cnf :: func(phi: ^Formula_CNF) -> Nat {
	0 if phi == nil else
	size_clause_cnf(phi.clause) if phi.kind == .Clause else
	1 + size_formula_cnf(phi.left) + size_formula_cnf(phi.right)
}
*/

// Constructors for the CNF datatypes.

// @Verif ensures result.kind == .Bottom
cnf_bottom_literal :: proc() -> Cnf_Literal { return Cnf_Literal{kind = .Bottom} }

// @Verif ensures result.kind == .Variable && result.variable == index
cnf_variable_literal :: proc(index: int) -> Cnf_Literal { return Cnf_Literal{kind = .Variable, variable = index} }

// @Verif ensures result != nil && result.kind == .Literal && result.literal == literal
wi_literal :: proc(literal: Cnf_Literal) -> ^Formula_With_Implication {
	return new_clone(Formula_With_Implication{kind = .Literal, literal = literal})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .And && result.left == left && result.right == right
wi_and :: proc(left, right: ^Formula_With_Implication) -> ^Formula_With_Implication {
	return new_clone(Formula_With_Implication{kind = .And, left = left, right = right})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Or && result.left == left && result.right == right
wi_or :: proc(left, right: ^Formula_With_Implication) -> ^Formula_With_Implication {
	return new_clone(Formula_With_Implication{kind = .Or, left = left, right = right})
}

// @Verif requires child != nil
// @Verif ensures result != nil && result.kind == .Negation && result.left == child
wi_negation :: proc(child: ^Formula_With_Implication) -> ^Formula_With_Implication {
	return new_clone(Formula_With_Implication{kind = .Negation, left = child})
}

// @Verif ensures result != nil && result.kind == .Literal && result.literal == literal
nnf_literal :: proc(literal: Cnf_Literal) -> ^Formula_NNF {
	return new_clone(Formula_NNF{kind = .Literal, literal = literal})
}

// @Verif ensures result != nil && result.kind == .Negated_Literal && result.literal == literal
nnf_negated_literal :: proc(literal: Cnf_Literal) -> ^Formula_NNF {
	return new_clone(Formula_NNF{kind = .Negated_Literal, literal = literal})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .And && result.left == left && result.right == right
nnf_and :: proc(left, right: ^Formula_NNF) -> ^Formula_NNF {
	return new_clone(Formula_NNF{kind = .And, left = left, right = right})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Or && result.left == left && result.right == right
nnf_or :: proc(left, right: ^Formula_NNF) -> ^Formula_NNF {
	return new_clone(Formula_NNF{kind = .Or, left = left, right = right})
}

// @Verif ensures result != nil && result.kind == .Literal && result.literal == literal
clause_literal :: proc(literal: Cnf_Literal) -> ^Clause_CNF {
	return new_clone(Clause_CNF{kind = .Literal, literal = literal})
}

// @Verif ensures result != nil && result.kind == .Negated_Literal && result.literal == literal
clause_negated_literal :: proc(literal: Cnf_Literal) -> ^Clause_CNF {
	return new_clone(Clause_CNF{kind = .Negated_Literal, literal = literal})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Or && result.left == left && result.right == right
clause_or :: proc(left, right: ^Clause_CNF) -> ^Clause_CNF {
	return new_clone(Clause_CNF{kind = .Or, left = left, right = right})
}

// @Verif requires clause != nil
// @Verif ensures result != nil && result.kind == .Clause && result.clause == clause
cnf_clause :: proc(clause: ^Clause_CNF) -> ^Formula_CNF {
	return new_clone(Formula_CNF{kind = .Clause, clause = clause})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .And && result.left == left && result.right == right
cnf_and :: proc(left, right: ^Formula_CNF) -> ^Formula_CNF {
	return new_clone(Formula_CNF{kind = .And, left = left, right = right})
}

// The T module: implication-free form, negation normal form, distribution, and CNF.

/* @Verif
requires well_formed_formula(expression)
ensures result != nil
ensures well_formed_formula_with_implication(result)
ensures eval_formula_with_implication(result, values) == eval_formula(expression, values)
*/
implication_free :: proc(expression: ^Formula, values: []bool) -> ^Formula_With_Implication {
	if expression == nil do return wi_literal(cnf_bottom_literal())
	#partial switch expression.kind {
	case .Proposition:
		if expression.proposition do return wi_negation(wi_literal(cnf_bottom_literal()))
		return wi_literal(cnf_bottom_literal())
	case .Variable:
		return wi_literal(cnf_variable_literal(expression.variable))
	case .Negation:
		return wi_negation(implication_free(expression.left, values))
	case .Conjunction:
		return wi_and(implication_free(expression.left, values), implication_free(expression.right, values))
	case .Disjunction:
		return wi_or(implication_free(expression.left, values), implication_free(expression.right, values))
	case .Implication:
		return wi_or(wi_negation(implication_free(expression.left, values)), implication_free(expression.right, values))
	}
	return wi_literal(cnf_bottom_literal())
}

/* @Verif
requires well_formed_formula_with_implication(phi)
ensures result != nil
ensures well_formed_formula_nnf(result)
ensures eval_formula_nnf(result, values) == !eval_formula_with_implication(phi, values)
*/
to_nnf_negated :: proc(phi: ^Formula_With_Implication, values: []bool) -> ^Formula_NNF {
	#partial switch phi.kind {
	case .Literal:
		return nnf_negated_literal(phi.literal)
	case .Negation:
		return to_nnf(phi.left, values)
	case .And:
		return nnf_or(to_nnf_negated(phi.left, values), to_nnf_negated(phi.right, values))
	case .Or:
		return nnf_and(to_nnf_negated(phi.left, values), to_nnf_negated(phi.right, values))
	}
	return nnf_literal(cnf_bottom_literal())
}

/* @Verif
requires well_formed_formula_with_implication(phi)
ensures result != nil
ensures well_formed_formula_nnf(result)
ensures eval_formula_nnf(result, values) == eval_formula_with_implication(phi, values)
*/
to_nnf :: proc(phi: ^Formula_With_Implication, values: []bool) -> ^Formula_NNF {
	#partial switch phi.kind {
	case .Literal:
		return nnf_literal(phi.literal)
	case .And:
		return nnf_and(to_nnf(phi.left, values), to_nnf(phi.right, values))
	case .Or:
		return nnf_or(to_nnf(phi.left, values), to_nnf(phi.right, values))
	case .Negation:
		return to_nnf_negated(phi.left, values)
	}
	return nnf_literal(cnf_bottom_literal())
}

/* @Verif
requires well_formed_formula_cnf(left) && well_formed_formula_cnf(right)
ensures result != nil
ensures well_formed_formula_cnf(result)
ensures eval_formula_cnf(result, values) == (eval_formula_cnf(left, values) || eval_formula_cnf(right, values))
*/
distribute_cnf :: proc(left, right: ^Formula_CNF, values: []bool) -> ^Formula_CNF {
	if left.kind == .And {
		return cnf_and(distribute_cnf(left.left, right, values), distribute_cnf(left.right, right, values))
	}
	if right.kind == .And {
		return cnf_and(distribute_cnf(left, right.left, values), distribute_cnf(left, right.right, values))
	}
	return cnf_clause(clause_or(left.clause, right.clause))
}

/* @Verif
requires well_formed_formula_nnf(phi)
ensures result != nil
ensures well_formed_formula_cnf(result)
ensures eval_formula_cnf(result, values) == eval_formula_nnf(phi, values)
*/
to_cnf :: proc(phi: ^Formula_NNF, values: []bool) -> ^Formula_CNF {
	#partial switch phi.kind {
	case .Literal: return cnf_clause(clause_literal(phi.literal))
	case .Negated_Literal: return cnf_clause(clause_negated_literal(phi.literal))
	case .And: return cnf_and(to_cnf(phi.left, values), to_cnf(phi.right, values))
	case .Or: return distribute_cnf(to_cnf(phi.left, values), to_cnf(phi.right, values), values)
	}
	return cnf_clause(clause_literal(cnf_bottom_literal()))
}

/* @Verif
requires well_formed_formula(expression)
ensures result != nil
ensures well_formed_formula_cnf(result)
ensures eval_formula_cnf(result, values) == eval_formula(expression, values)
*/
convert_to_cnf :: proc(expression: ^Formula, values: []bool) -> ^Formula_CNF {
	return to_cnf(to_nnf(implication_free(expression, values), values), values)
}

// Concrete counterparts of the eval_* preds, for runtime tests.
// @Verif ensures result == eval_formula_with_implication(phi, values)
eval_formula_with_implication_value :: proc(phi: ^Formula_With_Implication, values: []bool) -> bool {
	if phi == nil do return false
	#partial switch phi.kind {
	case .Literal: return eval_cnf_literal_value(phi.literal, values)
	case .And: return eval_formula_with_implication_value(phi.left, values) && eval_formula_with_implication_value(phi.right, values)
	case .Or: return eval_formula_with_implication_value(phi.left, values) || eval_formula_with_implication_value(phi.right, values)
	case .Negation: return !eval_formula_with_implication_value(phi.left, values)
	}
	return false
}

// @Verif ensures result == eval_formula_nnf(phi, values)
eval_formula_nnf_value :: proc(phi: ^Formula_NNF, values: []bool) -> bool {
	if phi == nil do return false
	#partial switch phi.kind {
	case .Literal: return eval_cnf_literal_value(phi.literal, values)
	case .Negated_Literal: return !eval_cnf_literal_value(phi.literal, values)
	case .And: return eval_formula_nnf_value(phi.left, values) && eval_formula_nnf_value(phi.right, values)
	case .Or: return eval_formula_nnf_value(phi.left, values) || eval_formula_nnf_value(phi.right, values)
	}
	return false
}

// @Verif ensures result == eval_clause_cnf(phi, values)
eval_clause_cnf_value :: proc(phi: ^Clause_CNF, values: []bool) -> bool {
	if phi == nil do return false
	#partial switch phi.kind {
	case .Literal: return eval_cnf_literal_value(phi.literal, values)
	case .Negated_Literal: return !eval_cnf_literal_value(phi.literal, values)
	case .Or: return eval_clause_cnf_value(phi.left, values) || eval_clause_cnf_value(phi.right, values)
	}
	return false
}

// @Verif ensures result == eval_formula_cnf(phi, values)
eval_formula_cnf_value :: proc(phi: ^Formula_CNF, values: []bool) -> bool {
	if phi == nil do return false
	#partial switch phi.kind {
	case .Clause: return eval_clause_cnf_value(phi.clause, values)
	case .And: return eval_formula_cnf_value(phi.left, values) && eval_formula_cnf_value(phi.right, values)
	}
	return false
}
