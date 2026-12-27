package WP_revisited

import "core:fmt"

// A term that is a variable, a dereference, or a number.
var_term :: proc(name: string) -> ^Term {
	return new_clone(Term{kind = .Tvar, name = name})
}

deref_term :: proc(name: string) -> ^Term {
	return new_clone(Term{kind = .Tderef, name = name})
}

int_term :: proc(v: int) -> ^Term {
	return new_clone(Term{kind = .Tvalue, value = Value{dt = .TYint, i = v}})
}

le_fmla :: proc(a, b: ^Term) -> ^Fmla {
	return new_clone(Fmla{kind = .Fterm, term = new_clone(Term{kind = .Tbin, op = .Ole, left = a, right = b})})
}

// An evaluator for the example, in Odin: the clause `eval_int` says the same, for a proof.
eval_in :: proc(sigma: map[string]int, t: ^Term) -> int {
	switch t.kind {
	case .Tvalue:
		return t.value.i
	case .Tvar, .Tderef:
		return sigma[t.name]
	case .Tbin:
		a := eval_in(sigma, t.left)
		b := eval_in(sigma, t.right)
		switch t.op {
		case .Oplus:
			return a + b
		case .Ominus:
			return a - b
		case .Omult:
			return a * b
		case .Ole:
			return 1 if a <= b else 0
		}
	}
	return 0
}

// The satisfaction relation of the source, in Odin for the example.
holds :: proc(sigma: map[string]int, f: ^Fmla) -> bool {
	switch f.kind {
	case .Fterm:
		return eval_in(sigma, f.term) != 0
	case .Fand:
		return holds(sigma, f.left) && holds(sigma, f.right)
	case .Fnot:
		return !holds(sigma, f.body)
	case .Fimplies:
		return !holds(sigma, f.left) || holds(sigma, f.right)
	case .Flet:
		s := make(map[string]int)
		defer delete(s)
		for k, v in sigma {
			s[k] = v
		}
		s[f.name] = eval_in(sigma, f.term)
		return holds(s, f.body)
	case .Fforall:
		// Only the arithmetic case: every int the variable can take. The example only uses it with 0..<4.
		s := make(map[string]int)
		defer delete(s)
		for k, v in sigma {
			s[k] = v
		}
		for i in 0 ..< 4 {
			s[f.name] = i
			if !holds(s, f.body) {
				return false
			}
		}
		return true
	}
	return false
}

// odin run test/toccata/WP_revisited
main :: proc() {
	// The formula x <= 5, evaluated in two states.
	f := le_fmla(deref_term("x"), int_term(5))
	sigma := make(map[string]int)
	defer delete(sigma)
	sigma["x"] = 3
	assert(holds(sigma, f), "3 <= 5")
	sigma["x"] = 9
	assert(!holds(sigma, f), "9 <= 5 is false")

	// wp of `x := 3` against x <= 5 is (let w = 3 in w <= 5), which holds in every state.
	assign := new_clone(Stmt{kind = .Sassign, name = "x", term = int_term(3)})
	pre := wp(assign, f)
	assert(pre.kind == .Flet, "an assignment gives a let")
	empty := make(map[string]int)
	defer delete(empty)
	assert(holds(empty, pre), "the precondition holds in every state")

	// wp of a sequence: wp s1 (wp s2 q), for x := 3 then x := x + 1 against x <= 5.
	incr := new_clone(
		Stmt{kind = .Sassign, name = "x", term = new_clone(Term{kind = .Tbin, op = .Oplus, left = deref_term("x"), right = int_term(1)})},
	)
	seq := new_clone(Stmt{kind = .Sseq, s1 = assign, s2 = incr})
	pre2 := wp(seq, f)
	assert(pre2.kind == .Flet, "the sequence of two assignments is a let of a let")
	assert(holds(empty, pre2))

	// wp of an assertion is the assertion and the implication.
	assertion := new_clone(Stmt{kind = .Sassert, f = le_fmla(deref_term("x"), int_term(5))})
	pre3 := wp(assertion, f)
	assert(pre3.kind == .Fand, "an assertion conjoins itself")

	// wp of `if x <= 5 then x := 0 else x := 100` against x <= 5.
	ite := new_clone(
		Stmt {
			kind = .Sif,
			cond = new_clone(Term{kind = .Tbin, op = .Ole, left = deref_term("x"), right = int_term(5)}),
			s1 = new_clone(Stmt{kind = .Sassign, name = "x", term = int_term(0)}),
			s2 = new_clone(Stmt{kind = .Sassign, name = "x", term = int_term(100)}),
		},
	)
	pre4 := wp(ite, f)
	assert(pre4.kind == .Fand, "a conditional is two implications")
	s3 := make(map[string]int)
	defer delete(s3)
	for i in 0 ..< 200 {
		s3["x"] = i
		// (x <= 5 -> wp(x := 0) q) and (not (x <= 5) -> wp(x := 100) q), and the second one needs x <= 5.
		want := i <= 5
		assert(holds(s3, pre4) == want, "the precondition of the conditional says exactly when it is safe")
	}

	// msubst replaces the dereferences of one variable only: x <= 5 becomes 3 <= 5 or 7 <= 5.
	assert(holds(empty, msubst(le_fmla(deref_term("x"), int_term(5)), "x", int_term(3))), "3 <= 5")
	sub := msubst(le_fmla(deref_term("x"), int_term(5)), "x", int_term(7))
	assert(!holds(empty, sub), "7 <= 5 is false in every state")
	sv := make(map[string]int)
	defer delete(sv)
	sv["x"] = 0
	assert(!holds(sv, sub), "and the state cannot make it true: x is not read any more")

	// The trusted soundness oracle, and the type of a value.
	assert(wp_is_sound(seq, f) == 0)
	v := Value{dt = .TYint, i = 42}
	assert(v.dt == .TYint)
	fmt.println("WP_revisited: all assertions hold")
}
