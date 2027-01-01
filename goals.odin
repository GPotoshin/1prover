package main

import "core:fmt"

/*
WHAT HAS TO BE SHOWN

Every check, every clause that a run looks at and every message about one of them has the same Goal in it. Its sentences are only made for
somebody who reads them, so nothing is ever found out from a text: another word in a message changes no proof.
*/

Goal_Kind :: enum u8 {
	Step,        // of the code: an index, a division, a pointer
	Call,        // the requires of what is called
	Assert,
	Before_Loop, // an invariant
	After_Round, // the same one
	Smaller,     // so it ends
	No_Larger,
	Return,      // an ensures
	Write,       // a modifies
	Lemma,
	Question,    // from -ask
	Defined, Fits, // see defined.odin
	Finite,      // see finite.odin
	Axioms,
}

Goal :: struct {
	kind: Goal_Kind,
	clause: string, // with its keyword, like 'requires x > 0', and for a Step what would go wrong
	whose: string, // is called, or gets smaller, or has this invariant
	called_from: string, // if it is in the body of something else that is executed there
}

step :: proc(what: string) -> Goal { return {kind = .Step, clause = what} }

is_same_clause :: proc(a, b: Goal) -> bool {
	is_invariant :: proc(goal: Goal) -> bool { return goal.kind == .Before_Loop || goal.kind == .After_Round }
	return (a.kind == b.kind || is_invariant(a) && is_invariant(b)) && a.clause == b.clause && a.whose == b.whose
}

is_same_goal :: proc(a, b: Goal) -> bool { return a.kind == b.kind && is_same_clause(a, b) }

// Clauses that only help the proof. If one is wrong, the code can still be right.
is_help :: proc(goal: Goal) -> bool { return goal.kind == .Before_Loop || goal.kind == .After_Round || goal.kind == .Smaller || goal.kind == .No_Larger || goal.kind == .Assert }

// Then the procedure doesn't do what it promises, whatever its other clauses are.
is_promise :: proc(goal: Goal) -> bool { return goal.kind == .Return || goal.kind == .Lemma || goal.kind == .Write }

clause_of :: proc(goal: Goal) -> string {
	#partial switch goal.kind {
	case .Step, .Defined, .Fits, .Finite: return goal.clause
	case .Lemma: return "what it says"
	case .Smaller, .No_Larger: return fmt.tprintf("the size at %s", goal.whose)
	case .Return: if goal.whose != "" do return fmt.tprintf("the '%s' of %s", goal.clause, goal.whose)
	case .Assert: if goal.clause == "" do return "the assert"
	}
	return fmt.tprintf("'%s'", goal.clause)
}

// Read as the end of 'maybe ...'
failure_of :: proc(goal: Goal) -> string {
	text := ""
	switch goal.kind {
	case .Step, .Defined, .Finite: text = goal.clause
	case .Fits: text = fmt.tprintf("%s can overflow", goal.clause)
	case .Call: text = fmt.tprintf("the call of %s breaks its %s", goal.whose, clause_of(goal))
	case .Assert: text = "the assert fails" if goal.clause == "" else fmt.tprintf("the '%s' fails", goal.clause)
	case .Before_Loop: text = fmt.tprintf("%s doesn't hold before the loop", clause_of(goal))
	case .After_Round: text = fmt.tprintf("%s isn't kept by an iteration", clause_of(goal))
	case .Smaller: text = fmt.tprintf("%s makes nothing smaller", goal.whose)
	case .No_Larger: text = fmt.tprintf("%s makes something larger", goal.whose)
	case .Return: text = fmt.tprintf("the return breaks %s", clause_of(goal))
	case .Lemma: text = "what it says isn't always true"
	case .Write: text = fmt.tprintf("it changes something that isn't in %s", clause_of(goal))
	case .Question: text = fmt.tprintf("%s isn't always true there", clause_of(goal))
	case .Axioms: text = "the axioms contradict each other"
	}
	text = without_marks(text)
	return text if goal.called_from == "" else fmt.tprintf("%s, called by %s", text, goal.called_from)
}

success_of :: proc(goal: Goal) -> string {
	text := ""
	switch goal.kind {
	case .Step: text = fmt.tprintf("it never happens that %s", goal.clause)
	case .Defined: text = "every operation in a clause has a value"
	case .Fits: text = fmt.tprintf("%s never overflows", goal.clause)
	case .Finite: text = "every float is finite"
	case .Call: text = fmt.tprintf("the call of %s keeps its %s", goal.whose, clause_of(goal))
	case .Assert: text = "the assert holds" if goal.clause == "" else fmt.tprintf("the '%s' holds", goal.clause)
	case .Before_Loop: text = fmt.tprintf("%s holds before the loop", clause_of(goal))
	case .After_Round: text = fmt.tprintf("%s is kept by every iteration", clause_of(goal))
	case .Smaller: text = fmt.tprintf("%s makes something smaller", goal.whose)
	case .No_Larger: text = fmt.tprintf("%s makes nothing larger", goal.whose)
	case .Return: text = fmt.tprintf("the return keeps %s", clause_of(goal))
	case .Lemma: text = "what it says is always true"
	case .Write: text = fmt.tprintf("every write is in %s", clause_of(goal))
	case .Question: text = fmt.tprintf("%s is always true there", clause_of(goal))
	case .Axioms: text = "the axioms fit together"
	}
	text = without_marks(text)
	return text if goal.called_from == "" else fmt.tprintf("%s, called by %s", text, goal.called_from)
}
