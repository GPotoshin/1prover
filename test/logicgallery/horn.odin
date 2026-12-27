package logicgallery

/*
A Horn rule says that a conjunction of known atoms implies one atom. The empty
conjunction is true. A rule with a false head forbids its entire body.
*/

Atomic_Formula_Kind :: enum { Top, Bot, Variable }

Atomic_Formula :: struct {
	kind:     Atomic_Formula_Kind,
	variable: int,
}

Atomic_List :: struct {
	atom: Atomic_Formula,
	next: ^Atomic_List,
}

Horn_Entry :: struct {
	negative: ^Atomic_List,
	positive: ^Right_Side,
	next:     ^Horn_Entry,
}

/* @Verif
eval_atomic_formula :: pred(atom: Atomic_Formula, values: []bool) -> bool {
	atom.kind == .Top ||
	atom.kind == .Variable && 0 <= atom.variable && atom.variable < len(values) && values[atom.variable]
}

eval_atomic_list :: pred(list: ^Atomic_List, values: []bool) -> bool {
	list == nil || eval_atomic_formula(list.atom, values) && eval_atomic_list(list.next, values)
}

eval_horn_entry :: pred(entry: ^Horn_Entry, values: []bool) -> bool {
	entry != nil && (!eval_atomic_list(entry.negative, values) || eval_right_side(entry.positive, values))
}

eval_horn_entries :: pred(entry: ^Horn_Entry, values: []bool) -> bool {
	entry == nil || eval_horn_entry(entry, values) && eval_horn_entries(entry.next, values)
}
*/

// @Verif ensures result.kind == .Top
atomic_top :: proc() -> Atomic_Formula { return Atomic_Formula{kind = .Top} }

// @Verif ensures result.kind == .Bot
atomic_bot :: proc() -> Atomic_Formula { return Atomic_Formula{kind = .Bot} }

// @Verif ensures result.kind == .Variable && result.variable == index
atomic_variable :: proc(index: int) -> Atomic_Formula { return Atomic_Formula{kind = .Variable, variable = index} }

// @Verif ensures result != nil && result.atom == atom && result.next == next
atomic_list :: proc(atom: Atomic_Formula, next: ^Atomic_List) -> ^Atomic_List {
	return new_clone(Atomic_List{atom = atom, next = next})
}

// @Verif requires positive != nil
// @Verif ensures result != nil && result.negative == negative && result.positive == positive && result.next == next
horn_entry :: proc(negative: ^Atomic_List, positive: ^Right_Side, next: ^Horn_Entry) -> ^Horn_Entry {
	return new_clone(Horn_Entry{negative = negative, positive = positive, next = next})
}

// The conversion functions from the Converts module.
// @Verif ensures result.kind == .Variable && result.variable == index
convert_variable_atomic :: proc(index: int) -> Atomic_Formula { return atomic_variable(index) }

// @Verif requires side != nil
// @Verif ensures side.kind == .Variable ==> result.kind == .Variable && result.variable == side.variable
// @Verif ensures side.kind == .Proposition && side.proposition ==> result.kind == .Top
// @Verif ensures side.kind == .Proposition && !side.proposition ==> result.kind == .Bot
convert_right_side_atomic :: proc(side: ^Right_Side) -> Atomic_Formula {
	if side.kind == .Variable do return atomic_variable(side.variable)
	if side.proposition do return atomic_top()
	return atomic_bot()
}

// Connect the tree produced by Hornify to the list used for propagation.
// Accumulating into a suffix avoids copying the list after each conjunction.
/* @Verif
requires well_formed_conjunction(body)
ensures eval_atomic_list(result, values) == (eval_conj_pliteral(body, values) && eval_atomic_list(rest, values))
*/
prepend_atoms :: proc(body: ^Conj_Pliteral, rest: ^Atomic_List, values: []bool) -> ^Atomic_List {
	if body.kind == .Literal {
		atom := atomic_bot()
		if body.literal.kind == .Variable do atom = atomic_variable(body.literal.variable)
		return atomic_list(atom, rest)
	}
	suffix := prepend_atoms(body.right, rest, values)
	return prepend_atoms(body.left, suffix, values)
}

/* @Verif
requires well_formed_horn_clause(h)
ensures eval_horn_entries(result, values) == (eval_horn_clause(h, values) && eval_horn_entries(rest, values))
*/
prepend_entries :: proc(h: ^Horn_Clause, rest: ^Horn_Entry, values: []bool) -> ^Horn_Entry {
	if h.kind == .And {
		suffix := prepend_entries(h.right, rest, values)
		return prepend_entries(h.left, suffix, values)
	}
	body: ^Atomic_List
	if h.basic.left.kind == .Positive do body = prepend_atoms(h.basic.left.conjunction, nil, values)
	return horn_entry(body, h.basic.right, rest)
}

// An assignment lists the variables that are true. Constants have their usual values.
// Negative indices are false, as in eval_atomic_formula.
/* @Verif
marked :: pred(f: ^Atomic_List, x: int) -> bool {
	f != nil && (f.atom.kind == .Variable && f.atom.variable == x || marked(f.next, x))
}
holds_atom :: pred(a: Atomic_Formula, f: ^Atomic_List) -> bool {
	a.kind == .Top || a.kind == .Variable && a.variable >= 0 && marked(f, a.variable)
}
holds_all :: pred(body, f: ^Atomic_List) -> bool {
	body == nil || holds_atom(body.atom, f) && holds_all(body.next, f)
}
holds_head :: pred(h: ^Right_Side, f: ^Atomic_List) -> bool {
	h != nil && (h.proposition if h.kind == .Proposition else h.variable >= 0 && marked(f, h.variable))
}
models :: pred(entries: ^Horn_Entry, f: ^Atomic_List) -> bool {
	entries == nil || (!holds_all(entries.negative, f) || holds_head(entries.positive, f)) && models(entries.next, f)
}
subset :: pred(a, b: ^Atomic_List) -> bool {
	forall x: int :: marked(a, x) ==> marked(b, x)
}

body_grows :: lemma(body, a, b: ^Atomic_List) {
	requires subset(a, b) && holds_all(body, a)
	ensures holds_all(body, b)
	decreases body
}

// Relate the solver's finite set of true variables to the slice used by the evaluator.
represents :: pred(m: ^Atomic_List, values: []bool) -> bool {
	forall i: int :: i >= 0 ==> marked(m, i) == lookup_value(values, i)
}
body_agrees :: lemma(body, m: ^Atomic_List, values: []bool) {
	requires represents(m, values)
	ensures holds_all(body, m) == eval_atomic_list(body, values)
	decreases body
}
model_agrees :: lemma(entries: ^Horn_Entry, m: ^Atomic_List, values: []bool) {
	requires represents(m, values)
	ensures models(entries, m) == eval_horn_entries(entries, values)
	decreases entries
	use body_agrees(entries.negative, m, values)
}
*/

// @Verif ensures result == marked(facts, x)
marked_variable :: proc(facts: ^Atomic_List, x: int) -> bool {
	if facts == nil do return false
	if facts.atom.kind == .Variable && facts.atom.variable == x do return true
	return marked_variable(facts.next, x)
}

// @Verif ensures result == holds_all(negative, facts)
negative_list_is_known :: proc(negative, facts: ^Atomic_List) -> bool {
	if negative == nil do return true
	atom := negative.atom
	if atom.kind == .Bot do return false
	if atom.kind == .Variable && (atom.variable < 0 || !marked_variable(facts, atom.variable)) do return false
	return negative_list_is_known(negative.next, facts)
}

// Solve the tail first. If its least model triggers the first rule, its head is
// necessary in every model. Add the missing fact and close the tail again.
/* @Verif
ensures ok ==> subset(facts, solution) && models(entries, solution)
ensures forall m: ^Atomic_List :: models(entries, m) && subset(facts, m) ==> ok && subset(solution, m)
*/
close_horn :: proc(entries: ^Horn_Entry, facts: ^Atomic_List) -> (solution: ^Atomic_List, ok: bool) {
	if entries == nil do return facts, true
	tail, possible := close_horn(entries.next, facts)
	if !possible do return nil, false
	if !negative_list_is_known(entries.negative, tail) do return tail, true
	// @Verif use forall m: ^Atomic_List :: body_grows(entries.negative, tail, m)
	head := entries.positive
	if head == nil do return nil, false
	if head.kind == .Proposition do return tail, head.proposition
	if head.variable < 0 do return nil, false
	if marked_variable(tail, head.variable) do return tail, true
	more := atomic_list(atomic_variable(head.variable), tail)
	return close_horn(entries.next, more)
}

// @Verif ensures result == (exists m: ^Atomic_List :: models(entries, m))
horn_satisfiable :: proc(entries: ^Horn_Entry) -> bool {
	_, ok := close_horn(entries, nil)
	return ok
}
