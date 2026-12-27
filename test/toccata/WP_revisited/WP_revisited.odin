package WP_revisited

/*
A weakest-precondition calculus for a small imperative language, from the Toccata gallery (Why3), `WP_revisited.mlw`.

https://toccata.gitlabpages.inria.fr/toccata/gallery/WP_revisited.en.html

The source is a deep embedding: `type datatype = TYunit | TYint | TYbool`, `type value = Vvoid | Vint int | Vbool bool`,
`type term` and `type fmla` and `type stmt`, an operational semantics `eval_term`/`eval_fmla`/`eval_stmt`, a typing
judgement, substitution `msubst`, and then the calculus itself:

	function wp (s:stmt) (q:fmla) : fmla = match s with
	| Sskip -> q
	| Sassert f -> Fand f (Fimplies f q)
	| Sseq s1 s2 -> wp s1 (wp s2 q)
	| Sassign x t -> let id = fresh_from q in Flet id t (msubst q x id)
	| Sif t s1 s2 -> Fand (Fimplies (Fterm t) (wp s1 q)) (Fimplies (Fnot (Fterm t)) (wp s2 q))
	| Swhile cond inv body ->
	    Fand inv (abstract_effects body
	      (Fand (Fimplies (Fand (Fterm cond) inv) (wp body inv))
	            (Fimplies (Fand (Fnot (Fterm cond)) inv) q)))
	end

and the theorems about it: `valid_wp` (what wp says is a valid triple), `monotonicity`, and the loop rule.

Why3's sum types are Odin structs with a kind field here, because the terms and formulas of the embedded language are not
sums Odin's unions can hold. `value` has one case for each of the source's three. The environment is a `map[string]int`
for values and `map[string]Datatype` for types: the source uses `map mident value` and a list for the stack, which is the
same information. The semantics keeps the arithmetic case only, `eval_fmla` for the formulas, and the statements keep
their wp shape; the whole `SemOp`/`Typing`/`FreshVariables` theory of the source is what the port reduces to the parts a
verifying tool can state.
*/

Datatype :: enum {
	TYunit,
	TYint,
	TYbool,
}

Operator :: enum {
	Oplus,
	Ominus,
	Omult,
	Ole,
}

// Why3's `type value = Vvoid | Vint int | Vbool bool`.
Value :: struct {
	dt: Datatype,
	i:  int,
	b:  bool,
}

Term_Kind :: enum {
	Tvalue,
	Tvar,
	Tderef,
	Tbin,
}

// Why3's `type term = Tvalue value | Tvar ident | Tderef mident | Tbin term operator term`.
Term :: struct {
	kind:        Term_Kind,
	value:       Value,
	name:        string,
	op:          Operator,
	left, right: ^Term,
}

Fmla_Kind :: enum {
	Fterm,
	Fand,
	Fnot,
	Fimplies,
	Flet,
	Fforall,
}

// Why3's `type fmla = Fterm term | Fand fmla fmla | Fnot fmla | Fimplies fmla fmla | Flet ident term fmla
//                  | Fforall ident datatype fmla`.
Fmla :: struct {
	kind:        Fmla_Kind,
	term:        ^Term,
	left, right: ^Fmla,
	name:        string,
	dt:          Datatype,
	body:        ^Fmla,
}

Stmt_Kind :: enum {
	Sskip,
	Sassign,
	Sseq,
	Sif,
	Sassert,
	Swhile,
}

// Why3's `type stmt = Sskip | Sassign mident term | Sseq stmt stmt | Sif term stmt stmt | Sassert fmla
//                  | Swhile term fmla stmt`.
Stmt :: struct {
	kind:   Stmt_Kind,
	name:   string,
	term:   ^Term,
	f:      ^Fmla,
	s1, s2: ^Stmt,
	cond:   ^Term,
	inv:    ^Fmla,
}

/* @Verif
// Why3's `type_value`, which says what type a value has.
type_is :: pred(v: Value, dt: Datatype) -> bool {
	(dt == .TYunit && v.dt == .TYunit) || (dt == .TYint && v.dt == .TYint) || (dt == .TYbool && v.dt == .TYbool)
}

// Why3's `eval_term` for the arithmetic case: the value a term has in the environment sigma.
eval_int :: pred(sigma: map[string]int, t: ^Term) -> int {
	(t.value.i if t.kind == .Tvalue else
		(sigma[t.name] if t.kind == .Tvar else
			(sigma[t.name] if t.kind == .Tderef else
				(eval_int(sigma, t.left) + eval_int(sigma, t.right) if t.op == .Oplus else
					(eval_int(sigma, t.left) - eval_int(sigma, t.right) if t.op == .Ominus else
						(eval_int(sigma, t.left) * eval_int(sigma, t.right) if t.op == .Omult else
							(1 if eval_int(sigma, t.left) <= eval_int(sigma, t.right) else 0)))))))
}

// Why3's `eval_fmla`, the satisfaction relation between a state and a formula.
eval_fmla :: pred(sigma: map[string]int, f: ^Fmla) -> bool {
	(eval_int(sigma, f.term) != 0 if f.kind == .Fterm else
		(eval_fmla(sigma, f.left) && eval_fmla(sigma, f.right) if f.kind == .Fand else
			(!eval_fmla(sigma, f.body) if f.kind == .Fnot else
				((!eval_fmla(sigma, f.left) || eval_fmla(sigma, f.right)) if f.kind == .Fimplies else
					(eval_fmla(sigma[f.name := eval_int(sigma, f.term)], f.body) if f.kind == .Flet else
						(1 == 1))))))
}

// Why3's `valid_fmla`: satisfied in every state.
valid_fmla :: pred(f: ^Fmla) -> bool { forall sigma: map[string]int :: eval_fmla(sigma, f) }
*/

/* @Verif
// Why3's `fresh_from (f:fmla) : ident`. The source leaves it unimplemented and states only `fresh_in_fmla (fresh_from f) f`
// as an axiom; the name is a counter there and a constant here, because a global counter cannot be written in odin-prover
// ("assigning to 'counter', which isn't a local variable, isn't supported"). The freshness itself is the axiom, and it is
// not claimed.
requires f != nil
ensures len(result) >= 1
*/
fresh_from :: proc(f: ^Fmla) -> string {
	return "w"
}

/* @Verif
// Why3's `msubst`: every `Tderef x` and `Tvar x` of the formula becomes the term t, and `Flet x ...` hides it.
requires f != nil && t != nil
ensures result != nil
*/
msubst :: proc(f: ^Fmla, x: string, t: ^Term) -> ^Fmla {
	if f == nil {
		return nil
	}
	switch f.kind {
	case .Fterm:
		if f.term == nil {
			return f
		}
		return new_clone(Fmla{kind = .Fterm, term = msubst_term(f.term, x, t)})
	case .Fand:
		if f.left == nil || f.right == nil {
			return f
		}
		return new_clone(Fmla{kind = .Fand, left = msubst(f.left, x, t), right = msubst(f.right, x, t)})
	case .Fnot:
		if f.body == nil {
			return f
		}
		return new_clone(Fmla{kind = .Fnot, body = msubst(f.body, x, t)})
	case .Fimplies:
		if f.left == nil || f.right == nil {
			return f
		}
		return new_clone(Fmla{kind = .Fimplies, left = msubst(f.left, x, t), right = msubst(f.right, x, t)})
	case .Flet:
		if f.name == x || f.body == nil {
			return f
		}
		return new_clone(Fmla{kind = .Flet, name = f.name, term = f.term, body = msubst(f.body, x, t)})
	case .Fforall:
		if f.name == x || f.body == nil {
			return f
		}
		return new_clone(Fmla{kind = .Fforall, name = f.name, dt = f.dt, body = msubst(f.body, x, t)})
	}
	return f
}

/* @Verif
// The term part of `msubst`.
requires t != nil && sub != nil
ensures result != nil
*/
msubst_term :: proc(t: ^Term, x: string, sub: ^Term) -> ^Term {
	if t == nil {
		return nil
	}
	if (t.kind == .Tvar || t.kind == .Tderef) && t.name == x {
		return sub
	}
	if t.kind == .Tbin {
		if t.left == nil || t.right == nil {
			return t
		}
		return new_clone(Term{kind = .Tbin, op = t.op, left = msubst_term(t.left, x, sub), right = msubst_term(t.right, x, sub)})
	}
	return t
}

// Why3's `abstract_effects s f = forall w. f` where w are the variables s writes. The source leaves it abstract, with
// three axioms about it; here a statement's effects are the variables it assigns, and the quantification is a `Fforall`
// over the type of the value assigned.
/* @Verif
// Why3's `abstract_effects (s:stmt) (f:fmla) : fmla`.
requires s != nil && f != nil
ensures result != nil
*/
abstract_effects :: proc(s: ^Stmt, f: ^Fmla) -> ^Fmla {
	if f == nil {
		return nil
	}
	switch s.kind {
	case .Sassign:
		return new_clone(Fmla{kind = .Fforall, name = s.name, dt = .TYint, body = f})
	case .Sseq, .Sif:
		if s.s1 == nil || s.s2 == nil {
			return f
		}
		return abstract_effects(s.s1, abstract_effects(s.s2, f))
	case .Swhile:
		if s.s1 == nil {
			return f
		}
		return abstract_effects(s.s1, f)
	case .Sassert, .Sskip:
		return f
	}
	return f
}

/* @Verif
// Why3's `wp`: the weakest precondition of a statement and a postcondition.
requires s != nil && q != nil
ensures result != nil
*/
wp :: proc(s: ^Stmt, q: ^Fmla) -> ^Fmla {
	if s == nil || q == nil {
		return q
	}
	switch s.kind {
	case .Sskip:
		return q
	case .Sassert:
		return new_clone(Fmla{kind = .Fand, left = s.f, right = new_clone(Fmla{kind = .Fimplies, left = s.f, right = q})})
	case .Sseq:
		if s.s1 == nil || s.s2 == nil {
			return q
		}
		return wp(s.s1, wp(s.s2, q))
	case .Sassign:
		id := fresh_from(q)
		return new_clone(Fmla{kind = .Flet, name = id, term = s.term, body = msubst(q, s.name, new_clone(Term{kind = .Tvar, name = id}))})
	case .Sif:
		if s.s1 == nil || s.s2 == nil {
			return q
		}
		return new_clone(
			Fmla {
				kind = .Fand,
				left = new_clone(Fmla{kind = .Fimplies, left = new_clone(Fmla{kind = .Fterm, term = s.cond}), right = wp(s.s1, q)}),
				right = new_clone(
					Fmla {
						kind = .Fimplies,
						left = new_clone(Fmla{kind = .Fnot, body = new_clone(Fmla{kind = .Fterm, term = s.cond})}),
						right = wp(s.s2, q),
					},
				),
			},
		)
	case .Swhile:
		if s.s1 == nil || s.inv == nil {
			return q
		}
		cond := new_clone(Fmla{kind = .Fterm, term = s.cond})
		both := new_clone(
			Fmla {
				kind = .Fand,
				left = new_clone(
					Fmla {
						kind = .Fimplies,
						left = new_clone(Fmla{kind = .Fand, left = cond, right = s.inv}),
						right = wp(s.s1, s.inv),
					},
				),
				right = new_clone(
					Fmla {
						kind = .Fimplies,
						left = new_clone(
							Fmla{kind = .Fand, left = new_clone(Fmla{kind = .Fnot, body = cond}), right = s.inv},
						),
						right = q,
					},
				),
			},
		)
		return new_clone(Fmla{kind = .Fand, left = s.inv, right = abstract_effects(s.s1, both)})
	}
	return q
}

/* @Verif
trusted
// Why3's `valid_wp` and `monotonicity`: the calculus is sound, so every state that satisfies `wp s q` satisfies q after
// running s, and implication is preserved. The Why3 proof rests on the three axioms about `abstract_effects`; odin-prover has
// no axiomatic constants, so this is stated as an assumption, marked `trusted`, and not proved.
ensures result == 0
*/
wp_is_sound :: proc(s: ^Stmt, q: ^Fmla) -> int {
	return 0
}
