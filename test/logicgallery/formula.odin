package logicgallery

/*
The gallery's PropositionalFormula theory.

formula = Prop bool | Var int | Neg formula | And formula formula | Or formula formula |
          Impl formula formula

The Why3 assignment is a function i -> t. Here it is a []bool, and an index outside the slice
evaluates to false. That keeps eval total; valid formulas simply stay within the slice.
*/

Formula_Kind :: enum {
	Proposition,
	Variable,
	Negation,
	Conjunction,
	Disjunction,
	Implication,
}

Formula :: struct {
	kind:        Formula_Kind,
	proposition: bool,
	variable:    int,
	left:        ^Formula,
	right:       ^Formula,
}

/* @Verif
lookup_value :: pred(values: []bool, index: int) -> bool {
	0 <= index && index < len(values) && values[index]
}

eval_formula :: pred(expression: ^Formula, values: []bool) -> bool {
	expression != nil && (
		expression.kind == .Proposition && expression.proposition ||
		expression.kind == .Variable && lookup_value(values, expression.variable) ||
		expression.kind == .Negation && !eval_formula(expression.left, values) ||
		expression.kind == .Conjunction && eval_formula(expression.left, values) && eval_formula(expression.right, values) ||
		expression.kind == .Disjunction && (eval_formula(expression.left, values) || eval_formula(expression.right, values)) ||
		expression.kind == .Implication && (!eval_formula(expression.left, values) || eval_formula(expression.right, values)))
}

// Substitution must eliminate variables even if leaving them in would give
// the right answer on this particular assignment.
ground :: pred(e: ^Formula) -> bool {
	e != nil && (e.kind == .Proposition ||
		e.kind == .Negation && ground(e.left) ||
		(e.kind == .Conjunction || e.kind == .Disjunction || e.kind == .Implication) &&
			ground(e.left) && ground(e.right))
}

ground_value :: lemma(e: ^Formula, a, b: []bool) {
	requires ground(e)
	ensures eval_formula(e, a) == eval_formula(e, b)
	decreases e
}
*/

// @Verif ensures result != nil && result.kind == .Proposition && result.proposition == value
proposition :: proc(value: bool) -> ^Formula {
	return new_clone(Formula{kind = .Proposition, proposition = value})
}

// @Verif ensures result != nil && result.kind == .Variable && result.variable == index
variable :: proc(index: int) -> ^Formula {
	return new_clone(Formula{kind = .Variable, variable = index})
}

// @Verif requires child != nil
// @Verif ensures result != nil && result.kind == .Negation && result.left == child
negation :: proc(child: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Negation, left = child})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Conjunction && result.left == left && result.right == right
conjunction :: proc(left, right: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Conjunction, left = left, right = right})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Disjunction && result.left == left && result.right == right
disjunction :: proc(left, right: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Disjunction, left = left, right = right})
}

// @Verif requires left != nil && right != nil
// @Verif ensures result != nil && result.kind == .Implication && result.left == left && result.right == right
implication :: proc(left, right: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Implication, left = left, right = right})
}

/* @Verif
ensures result != nil && ground(result)
ensures eval_formula(result, values) == eval_formula(expression, values)
*/
assign_formula :: proc(expression: ^Formula, values: []bool) -> ^Formula {
	if expression == nil do return proposition(false)
	#partial switch expression.kind {
	case .Proposition:
		return proposition(expression.proposition)
	case .Variable:
		index := expression.variable
		return proposition(0 <= index && index < len(values) && values[index])
	case .Negation:
		return negation(assign_formula(expression.left, values))
	case .Conjunction:
		return conjunction(assign_formula(expression.left, values), assign_formula(expression.right, values))
	case .Disjunction:
		return disjunction(assign_formula(expression.left, values), assign_formula(expression.right, values))
	case .Implication:
		return implication(assign_formula(expression.left, values), assign_formula(expression.right, values))
	}
	return proposition(false)
}

/* @Verif
ensures result == eval_formula(expression, values)
*/
evaluate_formula :: proc(expression: ^Formula, values: []bool) -> bool {
	if expression == nil do return false
	#partial switch expression.kind {
	case .Proposition: return expression.proposition
	case .Variable:
		index := expression.variable
		return 0 <= index && index < len(values) && values[index]
	case .Negation: return !evaluate_formula(expression.left, values)
	case .Conjunction: return evaluate_formula(expression.left, values) && evaluate_formula(expression.right, values)
	case .Disjunction: return evaluate_formula(expression.left, values) || evaluate_formula(expression.right, values)
	case .Implication: return !evaluate_formula(expression.left, values) || evaluate_formula(expression.right, values)
	}
	return false
}
